import Foundation

enum StickerStore {
    static func unlockedIDs(userDefaults: UserDefaults = .standard) -> Set<String> {
        let arr = userDefaults.object(forKey: KissfocusSettings.unlockedStickersKey) as? [String] ?? []
        return Set(arr)
    }

    static func setUnlockedIDs(_ ids: Set<String>, userDefaults: UserDefaults = .standard) {
        userDefaults.set(Array(ids).sorted(), forKey: KissfocusSettings.unlockedStickersKey)
    }

    static func selectedStickerID(userDefaults: UserDefaults = .standard) -> String? {
        userDefaults.object(forKey: KissfocusSettings.selectedStickerKey) as? String
    }

    static func setSelectedStickerID(_ id: String?, userDefaults: UserDefaults = .standard) {
        userDefaults.set(id, forKey: KissfocusSettings.selectedStickerKey)
    }

    /// Returns newly-unlocked sticker if any.
    static func unlockIfNeeded(totalStars: Int, themeID: String, userDefaults: UserDefaults = .standard) -> Sticker? {
        var unlocked = unlockedIDs(userDefaults: userDefaults)

        let candidates = StickerCatalog.all
            .filter { $0.themeID == themeID && $0.unlockStars <= totalStars }
            .sorted { $0.unlockStars < $1.unlockStars }

        var newlyUnlocked: Sticker?
        for s in candidates where !unlocked.contains(s.id) {
            unlocked.insert(s.id)
            newlyUnlocked = s
        }

        if newlyUnlocked != nil {
            setUnlockedIDs(unlocked, userDefaults: userDefaults)

            if selectedStickerID(userDefaults: userDefaults) == nil {
                setSelectedStickerID(newlyUnlocked?.id, userDefaults: userDefaults)
            }
        }

        return newlyUnlocked
    }

    /// Spend stars to unlock a sticker immediately. Returns true if purchased.
    static func purchaseSticker(id: String, costStars: Int, userDefaults: UserDefaults = .standard) -> Bool {
        guard costStars > 0 else { return false }
        guard StickerCatalog.by(id: id) != nil else { return false }

        var unlocked = unlockedIDs(userDefaults: userDefaults)
        guard !unlocked.contains(id) else { return false }

        let currentStars = KissfocusSettings.starsTotal(userDefaults: userDefaults)
        guard currentStars >= costStars else { return false }

        KissfocusSettings.setStarsTotal(currentStars - costStars, userDefaults: userDefaults)
        unlocked.insert(id)
        setUnlockedIDs(unlocked, userDefaults: userDefaults)
        return true
    }
}


