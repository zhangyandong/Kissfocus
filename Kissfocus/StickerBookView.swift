import SwiftUI

struct StickerBookView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(KissfocusSettings.themeKey) private var themeID: String = AppTheme.candy.id
    @AppStorage(KissfocusSettings.selectedStickerKey) private var selectedStickerID: String = ""
    @AppStorage(KissfocusSettings.starsTotalKey) private var starsTotal: Int = 0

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
                                guard isUnlocked else { return }
                                selectedStickerID = s.id
                                let settings = KissfocusSettings.current()
                                Feedback.click(soundEnabled: settings.soundEnabled, hapticsEnabled: settings.hapticsEnabled)
                            } label: {
                                VStack(spacing: 10) {
                                    Image(systemName: s.systemImage)
                                        .font(.system(size: 38, weight: .black))
                                        .foregroundStyle(isUnlocked ? Color.primary : Color.secondary.opacity(0.5))
                                        .padding(.top, 10)

                                    Text(s.name)
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundStyle(isUnlocked ? .primary : .secondary)

                                    Text(isUnlocked ? (isSelected ? "正在使用" : "点击使用") : "需要 \(s.unlockStars) ⭐️")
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
    }

    private func themeColor(_ theme: AppTheme) -> Color {
        switch theme {
        case .candy: return Color(red: 1.0, green: 0.45, blue: 0.85)
        case .space: return Color(red: 0.35, green: 0.45, blue: 1.0)
        case .forest: return Color(red: 0.20, green: 0.85, blue: 0.55)
        }
    }
}


