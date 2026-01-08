import Foundation
import Combine

@MainActor
final class KidPomodoroViewModel: ObservableObject {
    @Published private(set) var phase: PomodoroPhase = .focus
    @Published private(set) var isRunning = false
    @Published private(set) var remaining: TimeInterval = 0
    @Published private(set) var total: TimeInterval = 0
    @Published private(set) var roundInCycle: Int = 0
    @Published private(set) var didPauseForCurrentPhase = false

    @Published var showPhaseComplete = false
    @Published var nextPhase: PomodoroPhase?
    @Published var newlyUnlockedSticker: Sticker?

    private var timer: Timer?
    private var endDate: Date?

    init() {
        resetForCurrentPhase()
    }

    var progress: Double {
        guard total > 0 else { return 0 }
        return max(0, min(1, 1 - (remaining / total)))
    }

    func startOrPause() {
        let settings = KissfocusSettings.current()
        Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
        isRunning ? pause() : start()
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        endDate = Date().addingTimeInterval(remaining)
        startTimer()
        scheduleNotificationIfNeeded()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        didPauseForCurrentPhase = true
        stopTimer()
        tick()
        endDate = nil
        Task { await NotificationManager.cancelAll() }
    }

    func resetCurrentPhase() {
        let settings = KissfocusSettings.current()
        Feedback.warning(soundEnabled: false, hapticsEnabled: settings.hapticsEnabled)
        isRunning = false
        stopTimer()
        endDate = nil
        resetForCurrentPhase()
        showPhaseComplete = false
        nextPhase = nil
        newlyUnlockedSticker = nil
        Task { await NotificationManager.cancelAll() }
    }

    /// Apply updated duration settings immediately to the current phase.
    /// Keeps elapsed time the same, and updates remaining/total accordingly.
    func applyDurationSettingsChange() {
        guard !showPhaseComplete else { return }
        let settings = KissfocusSettings.current()
        let newTotal = duration(for: phase, settings: settings)

        // Preserve elapsed time across duration changes.
        let elapsed = max(0, total - remaining)
        total = newTotal
        remaining = max(0, newTotal - elapsed)

        if isRunning {
            endDate = Date().addingTimeInterval(remaining)
            scheduleNotificationIfNeeded()
        }
    }

    /// Allow skipping the current break and immediately starting a focus session.
    func skipBreakAndStartFocus() {
        guard !phase.isFocus else { return }
        let settings = KissfocusSettings.current()
        Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)

        // Stop current break countdown/notification.
        isRunning = false
        stopTimer()
        endDate = nil
        Task { await NotificationManager.cancelAll() }

        // Jump to focus and start.
        phase = .focus
        showPhaseComplete = false
        nextPhase = nil
        newlyUnlockedSticker = nil
        resetForCurrentPhase()
        start()
    }

    func continueAfterComplete() {
        guard showPhaseComplete else { return }
        phase = nextPhase ?? .focus
        showPhaseComplete = false
        nextPhase = nil
        newlyUnlockedSticker = nil
        resetForCurrentPhase()
    }

    func handleAppBecameActive() {
        if isRunning {
            tick()
            if remaining <= 0 {
                completePhase()
            }
        }
    }

    func refreshScheduledNotification() {
        if isRunning {
            scheduleNotificationIfNeeded()
        } else {
            Task { await NotificationManager.cancelAll() }
        }
    }

    /// Update current phase duration for this run only.
    /// Allowed only before the phase has ever started (i.e. not running, not paused, not showing completion overlay).
    func setCurrentPhaseDuration(minutes: Int) {
        guard !isRunning, !didPauseForCurrentPhase, !showPhaseComplete else { return }
        let clamped = max(1, minutes)
        total = TimeInterval(clamped * 60)
        remaining = total
        endDate = nil
    }

    // MARK: - Internal

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.tick()
                if self.remaining <= 0 {
                    self.completePhase()
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow.rounded(.down))
    }

    private func resetForCurrentPhase() {
        let settings = KissfocusSettings.current()
        total = duration(for: phase, settings: settings)
        remaining = total
        didPauseForCurrentPhase = false
    }

    private func duration(for phase: PomodoroPhase, settings: KissfocusSettings) -> TimeInterval {
        let minutes: Int
        switch phase {
        case .focus:
            minutes = settings.focusMinutes
        case .shortBreak:
            minutes = settings.shortBreakMinutes
        case .longBreak:
            minutes = settings.longBreakMinutes
        }
        return TimeInterval(minutes * 60)
    }

    private func completePhase() {
        let settings = KissfocusSettings.current()
        isRunning = false
        stopTimer()
        endDate = nil
        remaining = 0
        Task { await NotificationManager.cancelAll() }

        if phase.isFocus {
            roundInCycle += 1
            var stars = KissfocusSettings.starsTotal()
            stars += 1
            KissfocusSettings.setStarsTotal(stars)
            newlyUnlockedSticker = StickerStore.unlockIfNeeded(totalStars: stars, themeID: settings.themeID)
        }

        nextPhase = computeNextPhase(settings: settings)
        showPhaseComplete = true
        Feedback.success(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
    }

    private func scheduleNotificationIfNeeded() {
        let settings = KissfocusSettings.current()
        guard let endDate else { return }

        guard settings.notificationsEnabled else {
            Task { await NotificationManager.cancelAll() }
            return
        }

        let title = "Kissfocus"
        let body = "\(phase.title)结束啦！"
        Task {
            await NotificationManager.schedulePhaseEnd(
                title: title,
                body: body,
                fireDate: endDate,
                sound: settings.soundEnabled
            )
        }
    }

    private func computeNextPhase(settings: KissfocusSettings) -> PomodoroPhase {
        switch phase {
        case .focus:
            let shouldLongBreak = (roundInCycle % settings.roundsBeforeLongBreak == 0)
            return shouldLongBreak ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            return .focus
        }
    }
}


