import Foundation

struct Sticker: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var systemImage: String
    var themeID: String
    var unlockStars: Int
}

enum StickerCatalog {
    static let all: [Sticker] = [
        // Candy
        Sticker(id: "candy-1", name: "彩虹", systemImage: "rainbow", themeID: AppTheme.candy.id, unlockStars: 5),
        Sticker(id: "candy-2", name: "闪闪", systemImage: "sparkles", themeID: AppTheme.candy.id, unlockStars: 10),
        Sticker(id: "candy-3", name: "蛋糕", systemImage: "birthday.cake.fill", themeID: AppTheme.candy.id, unlockStars: 20),

        // Space
        Sticker(id: "space-1", name: "小火箭", systemImage: "rocket.fill", themeID: AppTheme.space.id, unlockStars: 5),
        Sticker(id: "space-2", name: "小行星", systemImage: "moon.stars.fill", themeID: AppTheme.space.id, unlockStars: 10),
        Sticker(id: "space-3", name: "星球", systemImage: "globe.asia.australia.fill", themeID: AppTheme.space.id, unlockStars: 20),

        // Forest
        Sticker(id: "forest-1", name: "瓢虫", systemImage: "ladybug.fill", themeID: AppTheme.forest.id, unlockStars: 5),
        Sticker(id: "forest-2", name: "小叶子", systemImage: "leaf.fill", themeID: AppTheme.forest.id, unlockStars: 10),
        Sticker(id: "forest-3", name: "小树", systemImage: "tree.fill", themeID: AppTheme.forest.id, unlockStars: 20),
    ]

    static func by(id: String) -> Sticker? {
        all.first(where: { $0.id == id })
    }

    static func stickers(for theme: AppTheme) -> [Sticker] {
        all.filter { $0.themeID == theme.id }.sorted { $0.unlockStars < $1.unlockStars }
    }
}


