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
        Sticker(id: "candy-4", name: "爱心糖", systemImage: "heart.fill", themeID: AppTheme.candy.id, unlockStars: 30),
        Sticker(id: "candy-5", name: "礼物盒", systemImage: "gift.fill", themeID: AppTheme.candy.id, unlockStars: 45),
        Sticker(id: "candy-6", name: "派对", systemImage: "party.popper.fill", themeID: AppTheme.candy.id, unlockStars: 60),
        Sticker(id: "candy-7", name: "气球", systemImage: "balloon.2.fill", themeID: AppTheme.candy.id, unlockStars: 80),

        // Space
        Sticker(id: "space-1", name: "小火箭", systemImage: "paperplane.fill", themeID: AppTheme.space.id, unlockStars: 5),
        Sticker(id: "space-2", name: "小行星", systemImage: "moon.stars.fill", themeID: AppTheme.space.id, unlockStars: 10),
        Sticker(id: "space-3", name: "星球", systemImage: "globe.asia.australia.fill", themeID: AppTheme.space.id, unlockStars: 20),
        Sticker(id: "space-4", name: "飞船", systemImage: "airplane", themeID: AppTheme.space.id, unlockStars: 30),
        Sticker(id: "space-5", name: "信号", systemImage: "antenna.radiowaves.left.and.right", themeID: AppTheme.space.id, unlockStars: 45),
        Sticker(id: "space-6", name: "观测", systemImage: "eye.fill", themeID: AppTheme.space.id, unlockStars: 60),
        Sticker(id: "space-7", name: "星星", systemImage: "star.fill", themeID: AppTheme.space.id, unlockStars: 80),

        // Forest
        Sticker(id: "forest-1", name: "瓢虫", systemImage: "ladybug.fill", themeID: AppTheme.forest.id, unlockStars: 5),
        Sticker(id: "forest-2", name: "小叶子", systemImage: "leaf.fill", themeID: AppTheme.forest.id, unlockStars: 10),
        Sticker(id: "forest-3", name: "小树", systemImage: "tree.fill", themeID: AppTheme.forest.id, unlockStars: 20),
        Sticker(id: "forest-4", name: "小兔子", systemImage: "hare.fill", themeID: AppTheme.forest.id, unlockStars: 30),
        Sticker(id: "forest-5", name: "小乌龟", systemImage: "tortoise.fill", themeID: AppTheme.forest.id, unlockStars: 45),
        Sticker(id: "forest-6", name: "脚印", systemImage: "pawprint.fill", themeID: AppTheme.forest.id, unlockStars: 60),
        Sticker(id: "forest-7", name: "小鸟", systemImage: "bird.fill", themeID: AppTheme.forest.id, unlockStars: 80),
    ]

    static func by(id: String) -> Sticker? {
        all.first(where: { $0.id == id })
    }

    static func stickers(for theme: AppTheme) -> [Sticker] {
        all.filter { $0.themeID == theme.id }.sorted { $0.unlockStars < $1.unlockStars }
    }
}


