import SwiftUI

struct KidPomodoroView: View {
    @StateObject private var vm = KidPomodoroViewModel()
    @Environment(\.scenePhase) private var scenePhase

    @State private var showSettings = false
    @State private var showTasks = false
    @State private var showStickers = false
    @State private var showPresetDialog = false
    @State private var pendingPresetTitle: String = ""
    @State private var pendingPresetDurations: PomodoroDurations = .normal
    @State private var showTaskPicker = false
    @State private var showStats = false

    @AppStorage(KissfocusSettings.themeKey) private var themeID: String = AppTheme.candy.id
    @AppStorage(KissfocusSettings.selectedStickerKey) private var selectedStickerID: String = ""
    @AppStorage(KissfocusSettings.notificationsEnabledKey) private var notificationsEnabled: Bool = false
    @AppStorage(KissfocusSettings.starsTotalKey) private var starsTotal: Int = 0
    @AppStorage(KissfocusSettings.dailyGoalStarsKey) private var dailyGoalStars: Int = 5
    @AppStorage(KissfocusSettings.dailyGoalRoundsKey) private var dailyGoalRounds: Int = 4
    @AppStorage(KissfocusSettings.selectedTaskIDKey) private var selectedTaskID: String = ""
    @AppStorage(KissfocusSettings.focusMinutesKey) private var focusMinutes: Int = 10
    @AppStorage(KissfocusSettings.shortBreakMinutesKey) private var shortBreakMinutes: Int = 3
    @AppStorage(KissfocusSettings.longBreakMinutesKey) private var longBreakMinutes: Int = 10

    var body: some View {
        GeometryReader { proxy in
            let minSide = min(proxy.size.width, proxy.size.height)
            let ringSize = max(260, min(380, minSide * 0.52))
            let contentLift = max(30, min(42, minSide * 0.045))

            ZStack {
                background

                VStack(spacing: 18) {
                    topBar
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                    presetBar
                        .padding(.horizontal, 20)

                    Spacer(minLength: 0)

                    VStack(spacing: 0) {
                        ZStack {
                            ProgressRingView(progress: vm.progress, tint: vm.phase.tint)
                                .frame(width: ringSize, height: ringSize)

                            Circle()
                                .fill(.ultraThinMaterial)
                                .opacity(0.28)
                                .frame(width: ringSize * 0.78, height: ringSize * 0.78)
                                .overlay {
                                    Circle()
                                        .strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                }

                            mascotBadge
                                .offset(x: ringSize * 0.28, y: -ringSize * 0.28)

                            VStack(spacing: 0) {
                                if canEditDuration {
                                    // Before starting: title + time near top, ruler at bottom.
                                    VStack(spacing: 0) {
                                        Label(vm.phase.title, systemImage: vm.phase.systemImage)
                                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                                            .foregroundStyle(.primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(.ultraThinMaterial, in: Capsule())
                                            .overlay {
                                                Capsule().strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                            }
                                            .padding(.top, 2)

                                        Text(vm.remaining.kiss_mmss)
                                            .font(.system(size: 72, weight: .black, design: .rounded))
                                            .monospacedDigit()
                                            .minimumScaleFactor(0.65)
                                            .lineLimit(1)
                                            .padding(.top, 10)
                                            .accessibilityLabel("剩余时间 \(vm.remaining.kiss_mmss)")
                                            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

                                        Spacer(minLength: 0)

                                        DurationRulerScrubber(
                                            minutes: currentTotalMinutes,
                                            range: 1...maxEditableMinutes,
                                            tint: vm.phase.tint,
                                            enabled: canEditDuration
                                        ) { newMinutes in
                                            vm.setCurrentPhaseDuration(minutes: newMinutes)
                                        }
                                        .frame(maxWidth: ringSize * 0.72)
                                        .padding(.bottom, 10)
                                    }
                                } else {
                                    // Running/paused: keep title + time vertically centered.
                                    VStack(spacing: 0) {
                                        Spacer(minLength: 0)

                                        Label(vm.phase.title, systemImage: vm.phase.systemImage)
                                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                                            .foregroundStyle(.primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(.ultraThinMaterial, in: Capsule())
                                            .overlay {
                                                Capsule().strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                            }

                                        Text(vm.remaining.kiss_mmss)
                                            .font(.system(size: 72, weight: .black, design: .rounded))
                                            .monospacedDigit()
                                            .minimumScaleFactor(0.65)
                                            .lineLimit(1)
                                            .padding(.top, 10)
                                            .accessibilityLabel("剩余时间 \(vm.remaining.kiss_mmss)")
                                            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

                                        Spacer(minLength: 0)
                                    }
                                }
                            }
                            .frame(height: ringSize * 0.62)
                            .padding(.horizontal, 18)
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)

                        VStack(spacing: 12) {
                            if !vm.phase.isFocus {
                                Button {
                                    vm.skipBreakAndStartFocus()
                                } label: {
                                    Text("开始专注")
                                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 18)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(PomodoroPhase.focus.tint)
                                .padding(.horizontal, 28)
                                .accessibilityLabel("开始专注")
                                .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 8)
                            }

                            ZStack {
                                if !vm.isRunning {
                                    Button {
                                        vm.startOrPause()
                                    } label: {
                                        Text(startButtonTitle)
                                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 18)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(vm.phase.tint)
                                    .shadow(color: .black.opacity(0.24), radius: 16, x: 0, y: 10)
                                } else {
                                    Button {
                                        vm.startOrPause()
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "pause.fill")
                                                .font(.system(size: 14, weight: .black))
                                            Text(pauseButtonTitle)
                                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        }
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 18)
                                        .background(.white.opacity(0.06), in: Capsule())
                                        .overlay {
                                            Capsule().strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(pauseButtonTitle)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 72) // keep layout stable across start/pause to avoid jumping
                            .padding(.horizontal, 28)
                        }
                    }
                    .offset(y: -contentLift)

                    Spacer(minLength: 0)
                }
                .padding(.bottom, 24)

                if vm.showPhaseComplete {
                    phaseCompleteOverlay
                        .transition(.opacity)
                }

                if shouldShowSlideToReset {
                    SlideToResetControl(title: "滑动重新来", enabled: true) {
                        vm.resetCurrentPhase()
                    }
                    .frame(maxWidth: 320)
                    .padding(.bottom, 22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showTasks) {
            TasksView()
        }
        .sheet(isPresented: $showStickers) {
            StickerBookView()
        }
        .sheet(isPresented: $showTaskPicker) {
            TaskPickerView()
        }
        .sheet(isPresented: $showStats) {
            StatsView()
        }
        .onChange(of: scenePhase) { _, newValue in
            if newValue == .active {
                vm.handleAppBecameActive()
            }
        }
        .onChange(of: notificationsEnabled) { _, _ in
            vm.refreshScheduledNotification()
        }
        .onChange(of: focusMinutes) { _, _ in
            vm.applyDurationSettingsChange()
        }
        .onChange(of: shortBreakMinutes) { _, _ in
            vm.applyDurationSettingsChange()
        }
        .onChange(of: longBreakMinutes) { _, _ in
            vm.applyDurationSettingsChange()
        }
        .confirmationDialog("应用预设：\(pendingPresetTitle)", isPresented: $showPresetDialog, titleVisibility: .visible) {
            Button("应用到本轮") {
                vm.applyPresetDurations(pendingPresetDurations, mode: .currentRun)
            }
            Button("应用到下轮") {
                vm.applyPresetDurations(pendingPresetDurations, mode: .nextRun)
            }
            Button("取消", role: .cancel) { }
        } message: {
            Text("你想把时长改到本轮（马上生效），还是下轮（下一次进入阶段时生效）？")
        }
    }

    private var background: some View {
        let theme = AppTheme.from(id: themeID)
        let gradient = theme.baseGradient(phaseTint: vm.phase.tint)
        return gradient
        .overlay {
            ThemeDecorationsView(theme: theme, accent: vm.phase.tint, accentKey: vm.phase.id)
        }
        .overlay {
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(theme.overlayMaterialOpacity)
        }
        .ignoresSafeArea()
    }

    private var topBar: some View {
        let today = FocusHistoryStore.todaySummary()
        let streak = FocusHistoryStore.currentStreak()
        return HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(starsTotal)")
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                    Text("今日 \(today.starsEarned)/\(dailyGoalStars) ⭐︎ · \(today.focusRounds)/\(dailyGoalRounds) 轮 · 连胜 \(streak) 天")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            Button {
                showStats = true
            } label: {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("统计")

            Button {
                showTasks = true
            } label: {
                Image(systemName: "checklist")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("任务")

            Button {
                showStickers = true
            } label: {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("贴纸册")

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.primary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("设置")
        }
    }

    private var presetBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                presetButton(title: "轻松", durations: .easy)
                presetButton(title: "默认", durations: .normal)
                presetButton(title: "挑战", durations: .challenge)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.08), lineWidth: 1)
            }

            Spacer()

            Button {
                guard canEditDuration else { return }
                showTaskPicker = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "checklist")
                        .font(.system(size: 14, weight: .black))
                    Text(selectedTaskTitle)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .disabled(!canEditDuration)
        }
        .opacity(canEditDuration ? 1.0 : 0.35)
    }

    private var selectedTaskTitle: String {
        guard !selectedTaskID.isEmpty else { return "选任务" }
        let tasks = TasksStore.loadTasks()
        return tasks.first(where: { $0.id == selectedTaskID })?.title ?? "选任务"
    }

    private func presetButton(title: String, durations: PomodoroDurations) -> some View {
        Button {
            guard canEditDuration else { return }
            pendingPresetTitle = title
            pendingPresetDurations = durations
            showPresetDialog = true
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(.white.opacity(0.06), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!canEditDuration)
        .accessibilityLabel("预设 \(title)")
    }

    private var phaseCompleteOverlay: some View {
        ZStack {
            Rectangle()
                .fill(.black.opacity(0.55))
                .ignoresSafeArea()

            VStack(spacing: 14) {
                ZStack {
                    if vm.phase.isFocus {
                        StarConfettiView(count: 26, tint: .yellow)
                            .frame(width: 320, height: 240)
                    }

                    VStack(spacing: 10) {
                        Text(vm.phase.isFocus ? "完成啦！" : "休息结束！")
                            .font(.system(size: 34, weight: .black, design: .rounded))

                        if vm.phase.isFocus {
                            Text("获得 1 颗星星")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.secondary)
                            if let s = vm.newlyUnlockedSticker {
                                HStack(spacing: 8) {
                                    Image(systemName: s.systemImage)
                                        .foregroundStyle(.yellow)
                                    Text("解锁贴纸：\(s.name)")
                                }
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.secondary)
                            }
                        } else {
                            Text("准备继续专注")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Button {
                    vm.continueAfterComplete()
                } label: {
                    Text(nextButtonTitle)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint((vm.nextPhase ?? .focus).tint)
            }
            .padding(22)
            .frame(maxWidth: 520)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(.white.opacity(0.08), lineWidth: 1)
            }
            .padding(.horizontal, 24)
        }
    }

    private var nextButtonTitle: String {
        switch vm.nextPhase ?? .focus {
        case .focus:
            return "继续专注"
        case .shortBreak:
            return "开始小休息"
        case .longBreak:
            return "开始大休息"
        }
    }

    private var startButtonTitle: String {
        if vm.phase.isFocus {
            return vm.didPauseForCurrentPhase ? "继续" : "开始"
        } else {
            return vm.didPauseForCurrentPhase ? "继续休息" : "开始休息"
        }
    }

    private var pauseButtonTitle: String {
        vm.phase.isFocus ? "暂停" : "暂停休息"
    }

    private var mascotBadge: some View {
        let theme = AppTheme.from(id: themeID)
        let sticker = StickerCatalog.by(id: selectedStickerID)
        let symbol = sticker?.systemImage ?? theme.mascotSymbol

        return Image(systemName: symbol)
            .font(.system(size: 28, weight: .black))
            .foregroundStyle(.primary)
            .padding(12)
            .background(.ultraThinMaterial, in: Circle())
            .overlay {
                Circle().strokeBorder(.white.opacity(0.10), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.22), radius: 12, x: 0, y: 6)
            .accessibilityHidden(true)
    }

    private var canEditDuration: Bool {
        !vm.isRunning && !vm.didPauseForCurrentPhase && !vm.showPhaseComplete
    }

    private var shouldShowSlideToReset: Bool {
        !vm.isRunning && vm.didPauseForCurrentPhase && !vm.showPhaseComplete
    }

    private var currentTotalMinutes: Int {
        max(1, Int((vm.total / 60).rounded()))
    }

    private var maxEditableMinutes: Int {
        switch vm.phase {
        case .focus, .longBreak:
            return 60
        case .shortBreak:
            return 30
        }
    }
}

#Preview {
    KidPomodoroView()
}


