import SwiftUI

struct StickerBookView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(KissfocusSettings.themeKey) private var themeID: String = AppTheme.candy.id
    @AppStorage(KissfocusSettings.selectedStickerKey) private var selectedStickerID: String = ""
    @AppStorage(KissfocusSettings.starsTotalKey) private var starsTotal: Int = 0
    @State private var toastText: String = ""
    @State private var showToast: Bool = false

    var body: some View {
        let theme = AppTheme.from(id: themeID)
        let unlocked = StickerStore.unlockedIDs()
        let stickers = StickerCatalog.stickers(for: theme)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: "star.fill").foregroundStyle(.yellow)
                        Text("星星：\(starsTotal)")
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                        Spacer()
                        Text(theme.title)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                        ForEach(stickers) { s in
                            let isUnlocked = unlocked.contains(s.id)
                            let isSelected = (selectedStickerID == s.id)

                            Button {
                                if isUnlocked {
                                    selectedStickerID = s.id
                                    let settings = KissfocusSettings.current()
                                    Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                                } else {
                                    // Try purchase with stars.
                                    let cost = s.unlockStars
                                    let ok = StickerStore.purchaseSticker(id: s.id, costStars: cost)
                                    guard ok else {
                                        toast("星星不够哦～")
                                        let settings = KissfocusSettings.current()
                                        Feedback.warning(soundEnabled: false, hapticsEnabled: settings.hapticsEnabled)
                                        return
                                    }

                                    starsTotal = KissfocusSettings.starsTotal()
                                    toast("兑换成功！-\(cost) ⭐︎")
                                    FocusHistoryStore.append(FocusEvent(kind: .stickerPurchase, starsAdded: -cost, stickerID: s.id))
                                    let settings = KissfocusSettings.current()
                                    Feedback.success(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                                }
                            } label: {
                                VStack(spacing: 10) {
                                    Image(systemName: s.systemImage)
                                        .font(.system(size: 38, weight: .black))
                                        .foregroundStyle(isUnlocked ? Color.primary : Color.secondary.opacity(0.5))
                                        .padding(.top, 10)

                                    Text(s.name)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(isUnlocked ? .primary : .secondary)

                                    Text(isUnlocked ? (isSelected ? "正在使用" : "点击使用") : "兑换 \(s.unlockStars) ⭐︎")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .padding(.bottom, 10)
                                }
                                .frame(maxWidth: .infinity)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .strokeBorder(isSelected ? themeColor(theme).opacity(0.8) : .white.opacity(0.08), lineWidth: isSelected ? 2 : 1)
                                }
                                .opacity(isUnlocked ? 1 : 0.55)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
                }
            }
            .navigationTitle("贴纸册")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .overlay(alignment: .top) {
            if showToast {
                Text(toastText)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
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
    }

    private func themeColor(_ theme: AppTheme) -> Color {
        switch theme {
        case .candy: return Color(red: 1.0, green: 0.45, blue: 0.85)
        case .space: return Color(red: 0.35, green: 0.45, blue: 1.0)
        case .forest: return Color(red: 0.20, green: 0.85, blue: 0.55)
        }
    }

    private func toast(_ text: String) {
        toastText = text
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.25)) {
                showToast = false
            }
        }
    }
}


