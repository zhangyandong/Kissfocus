import Foundation
import Combine

@MainActor
final class KidPomodoroViewModel: ObservableObject {
    @Published private(set) var phase: PomodoroPhase = .focus
    @Published private(set) var isRunning = false
    @Published private(set) var remaining: TimeInterval = 0
    @Published private(set) var total: TimeInterval = 0
    @Published private(set) var roundInCycle: Int = 0
    @Published private(set) var starsTotal: Int = 0

    @Published var showPhaseComplete = false
    @Published var nextPhase: PomodoroPhase?
    @Published var newlyUnlockedSticker: Sticker?

    private var timer: Timer?
    private var endDate: Date?

    init() {
        starsTotal = KissfocusSettings.starsTotal()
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
            starsTotal += 1
            KissfocusSettings.setStarsTotal(starsTotal)
            newlyUnlockedSticker = StickerStore.unlockIfNeeded(totalStars: starsTotal, themeID: settings.themeID)
        }

        nextPhase = computeNextPhase(settings: settings)
        showPhaseComplete = true
        Feedback.success(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
    }

    private func scheduleNotificationIfNeeded() {
        let settings = KissfocusSettings.current()
        guard settings.notificationsEnabled, let endDate else { return }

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


