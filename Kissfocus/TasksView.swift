import SwiftUI

struct TasksView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = TasksStore()

    @State private var customTitle = ""
    @State private var showRewardToast = false
    @State private var rewardText = ""

    private let presets: [String] = [
        "写作业", "阅读", "练琴", "画画", "整理玩具", "喝水", "收书包", "运动"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(presets, id: \.self) { p in
                            Button {
                                store.add(title: p)
                                let settings = KissfocusSettings.current()
                                Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                            } label: {
                                Text(p)
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 14)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }

                HStack(spacing: 10) {
                    TextField("自定义任务…", text: $customTitle)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))

                    Button {
                        store.add(title: customTitle)
                        customTitle = ""
                        let settings = KissfocusSettings.current()
                        Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                    } label: {
                        Text("添加")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .padding(.vertical, 10)
                            .padding(.horizontal, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal, 16)

                List {
                    if store.tasks.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "checklist")
                                .font(.system(size: 44, weight: .black))
                                .foregroundStyle(.secondary)
                            Text("先选一个任务吧")
                                .font(.system(size: 20, weight: .heavy, design: .rounded))
                            Text("完成任务就很棒！")
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 26)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(store.tasks) { t in
                            Button {
                                store.toggleDone(id: t.id)
                                let settings = KissfocusSettings.current()
                                Feedback.success(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: t.isDone ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 28, weight: .black))
                                        .foregroundStyle(t.isDone ? .green : .secondary)

                                    Text(t.title)
                                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                                        .foregroundStyle(t.isDone ? .secondary : .primary)

                                    Spacer()
                                }
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete(perform: store.delete)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("任务")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(role: .destructive) {
                        store.clearDone()
                    } label: {
                        Text("清空已完成")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .overlay(alignment: .top) {
            if showRewardToast {
                Text(rewardText)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay {
                        Capsule().strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    }
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onChange(of: store.lastReward) { _, newValue in
            guard let r = newValue else { return }
            var text = "太棒了！+ \(r.starsAdded) ⭐️"
            if let s = r.newlyUnlockedSticker {
                text += "  解锁：\(s.name)"
            }
            rewardText = text
            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                showRewardToast = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.25)) {
                    showRewardToast = false
                }
            }
        }
    }
}


