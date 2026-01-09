import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(KissfocusSettings.focusMinutesKey) private var focusMinutes: Int = 10
    @AppStorage(KissfocusSettings.shortBreakMinutesKey) private var shortBreakMinutes: Int = 3
    @AppStorage(KissfocusSettings.longBreakMinutesKey) private var longBreakMinutes: Int = 10
    @AppStorage(KissfocusSettings.roundsBeforeLongBreakKey) private var roundsBeforeLongBreak: Int = 4
    @AppStorage(KissfocusSettings.soundEnabledKey) private var soundEnabled: Bool = true
    @AppStorage(KissfocusSettings.hapticsEnabledKey) private var hapticsEnabled: Bool = true
    @AppStorage(KissfocusSettings.notificationsEnabledKey) private var notificationsEnabled: Bool = false
    @AppStorage(KissfocusSettings.themeKey) private var themeID: String = AppTheme.candy.id
    @AppStorage(KissfocusSettings.starsTotalKey) private var starsTotal: Int = 0
    @AppStorage(KissfocusSettings.dailyGoalStarsKey) private var dailyGoalStars: Int = 5
    @AppStorage(KissfocusSettings.dailyGoalRoundsKey) private var dailyGoalRounds: Int = 4

    @State private var showStickerBook = false
    @State private var notificationsDeniedAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("风格") {
                    Picker("选择风格", selection: $themeID) {
                        ForEach(AppTheme.allCases) { t in
                            Label(t.title, systemImage: t.icon).tag(t.id)
                        }
                    }

                    Button {
                        showStickerBook = true
                    } label: {
                        Label("打开贴纸册", systemImage: "square.grid.2x2.fill")
                    }
                }

                Section("儿童友好预设") {
                    HStack {
                        presetButton(title: "轻松", subtitle: "5/2") {
                            applyPreset(focus: 5, shortBreak: 2, longBreak: 8, rounds: 4)
                        }
                        presetButton(title: "默认", subtitle: "10/3") {
                            applyPreset(focus: 10, shortBreak: 3, longBreak: 10, rounds: 4)
                        }
                        presetButton(title: "挑战", subtitle: "15/5") {
                            applyPreset(focus: 15, shortBreak: 5, longBreak: 15, rounds: 4)
                        }
                    }
                }

                Section("时长（分钟）") {
                    Stepper("专注：\(focusMinutes)", value: $focusMinutes, in: 1...60, step: 1)
                    Stepper("小休息：\(shortBreakMinutes)", value: $shortBreakMinutes, in: 1...30, step: 1)
                    Stepper("大休息：\(longBreakMinutes)", value: $longBreakMinutes, in: 1...60, step: 1)
                    Stepper("几轮后大休息：\(roundsBeforeLongBreak)", value: $roundsBeforeLongBreak, in: 1...10, step: 1)
                }

                Section("提示") {
                    Toggle("声音", isOn: $soundEnabled)
                    Toggle("震动", isOn: $hapticsEnabled)
                    Toggle("到点提醒（通知）", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, newValue in
                            guard newValue else { return }
                            Task {
                                let ok = await NotificationManager.requestAuthorization()
                                if !ok {
                                    await MainActor.run {
                                        notificationsEnabled = false
                                        notificationsDeniedAlert = true
                                    }
                                }
                            }
                        }
                }

                Section("奖励") {
                    HStack {
                        Text("累计星星")
                        Spacer()
                        Text("\(starsTotal)")
                            .monospacedDigit()
                    }

                    Button(role: .destructive) {
                        starsTotal = 0
                    } label: {
                        Text("清空星星")
                    }
                }

                Section("今日目标") {
                    Stepper("目标星星：\(dailyGoalStars)", value: $dailyGoalStars, in: 1...50, step: 1)
                    Stepper("目标轮次：\(dailyGoalRounds)", value: $dailyGoalRounds, in: 1...20, step: 1)
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $showStickerBook) {
            StickerBookView()
        }
        .alert("通知权限未开启", isPresented: $notificationsDeniedAlert) {
            Button("知道了", role: .cancel) { }
        } message: {
            Text("请到系统设置里打开 Kissfocus 的通知权限。")
        }
    }

    private func presetButton(title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(title).font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
        .buttonStyle(.borderedProminent)
    }

    private func applyPreset(focus: Int, shortBreak: Int, longBreak: Int, rounds: Int) {
        focusMinutes = focus
        shortBreakMinutes = shortBreak
        longBreakMinutes = longBreak
        roundsBeforeLongBreak = rounds
    }
}


