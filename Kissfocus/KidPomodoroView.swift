import SwiftUI

struct KidPomodoroView: View {
    @StateObject private var vm = KidPomodoroViewModel()
    @Environment(\.scenePhase) private var scenePhase

    @State private var showSettings = false
    @State private var showTasks = false
    @State private var showStickers = false

    @AppStorage(KissfocusSettings.themeKey) private var themeID: String = AppTheme.candy.id
    @AppStorage(KissfocusSettings.selectedStickerKey) private var selectedStickerID: String = ""
    @AppStorage(KissfocusSettings.notificationsEnabledKey) private var notificationsEnabled: Bool = false
    @AppStorage(KissfocusSettings.starsTotalKey) private var starsTotal: Int = 0
    @AppStorage(KissfocusSettings.focusMinutesKey) private var focusMinutes: Int = 10
    @AppStorage(KissfocusSettings.shortBreakMinutesKey) private var shortBreakMinutes: Int = 3
    @AppStorage(KissfocusSettings.longBreakMinutesKey) private var longBreakMinutes: Int = 10

    var body: some View {
        GeometryReader { proxy in
            let minSide = min(proxy.size.width, proxy.size.height)
            let ringSize = max(260, min(380, minSide * 0.52))

            ZStack {
                background

                VStack(spacing: 18) {
                    topBar
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                    Spacer(minLength: 0)

                    ZStack {
                        ProgressRingView(progress: vm.progress, tint: vm.phase.tint)
                            .frame(width: ringSize, height: ringSize)

                        mascotBadge
                            .offset(x: ringSize * 0.28, y: -ringSize * 0.28)

                        VStack(spacing: 10) {
                            Label(vm.phase.title, systemImage: vm.phase.systemImage)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(.primary)

                            Text(vm.remaining.kiss_mmss)
                                .font(.system(size: 74, weight: .black, design: .rounded))
                                .monospacedDigit()
                                .minimumScaleFactor(0.65)
                                .lineLimit(1)

                            Text(vm.phase.isFocus ? "一起加油！" : "放松一下～")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 18)
                    }
                    .padding(.horizontal, 24)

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
                        }

                        Button {
                            vm.startOrPause()
                        } label: {
                            Text(primaryButtonTitle)
                                .font(.system(size: 28, weight: .heavy, design: .rounded))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(vm.phase.tint)
                        .padding(.horizontal, 28)

                        Button {
                            vm.resetCurrentPhase()
                        } label: {
                            Text("重新来")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundStyle(.secondary)
                                .background(.white.opacity(0.06), in: Capsule())
                                .overlay {
                                    Capsule().strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                        .disabled(vm.isRunning || !vm.didPauseForCurrentPhase)
                        .opacity((vm.isRunning || !vm.didPauseForCurrentPhase) ? 0.30 : 0.85)
                        .padding(.horizontal, 28)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.bottom, 24)

                if vm.showPhaseComplete {
                    phaseCompleteOverlay
                        .transition(.opacity)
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
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text("\(starsTotal)")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .monospacedDigit()
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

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

    private var primaryButtonTitle: String {
        if vm.phase.isFocus {
            return vm.isRunning ? "暂停" : "开始"
        } else {
            return vm.isRunning ? "暂停休息" : "开始休息"
        }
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
}

#Preview {
    KidPomodoroView()
}


