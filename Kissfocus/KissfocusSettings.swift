import Foundation

struct KissfocusSettings: Equatable {
    static let focusMinutesKey = "kissfocus.focusMinutes"
    static let shortBreakMinutesKey = "kissfocus.shortBreakMinutes"
    static let longBreakMinutesKey = "kissfocus.longBreakMinutes"
    static let roundsBeforeLongBreakKey = "kissfocus.roundsBeforeLongBreak"
    static let soundEnabledKey = "kissfocus.soundEnabled"
    static let hapticsEnabledKey = "kissfocus.hapticsEnabled"
    static let notificationsEnabledKey = "kissfocus.notificationsEnabled"
    static let themeKey = "kissfocus.theme"
    static let starsTotalKey = "kissfocus.starsTotal"
    static let focusEventsKey = "kissfocus.focusEvents"
    static let dailyGoalStarsKey = "kissfocus.dailyGoalStars"
    static let dailyGoalRoundsKey = "kissfocus.dailyGoalRounds"
    static let selectedTaskIDKey = "kissfocus.selectedTaskID"
    static let tasksKey = "kissfocus.tasks"
    static let unlockedStickersKey = "kissfocus.unlockedStickers"
    static let selectedStickerKey = "kissfocus.selectedSticker"

    var focusMinutes: Int
    var shortBreakMinutes: Int
    var longBreakMinutes: Int
    var roundsBeforeLongBreak: Int
    var soundEnabled: Bool
    var hapticsEnabled: Bool
    var notificationsEnabled: Bool
    var themeID: String

    static func current(userDefaults: UserDefaults = .standard) -> KissfocusSettings {
        let focus = userDefaults.object(forKey: focusMinutesKey) as? Int ?? 10
        let shortBreak = userDefaults.object(forKey: shortBreakMinutesKey) as? Int ?? 3
        let longBreak = userDefaults.object(forKey: longBreakMinutesKey) as? Int ?? 10
        let rounds = userDefaults.object(forKey: roundsBeforeLongBreakKey) as? Int ?? 4
        let sound = userDefaults.object(forKey: soundEnabledKey) as? Bool ?? true
        let haptics = userDefaults.object(forKey: hapticsEnabledKey) as? Bool ?? true
        let notifications = userDefaults.object(forKey: notificationsEnabledKey) as? Bool ?? false
        let themeID = userDefaults.object(forKey: themeKey) as? String ?? AppTheme.candy.id

        return KissfocusSettings(
            focusMinutes: max(1, focus),
            shortBreakMinutes: max(1, shortBreak),
            longBreakMinutes: max(1, longBreak),
            roundsBeforeLongBreak: max(1, rounds),
            soundEnabled: sound,
            hapticsEnabled: haptics,
            notificationsEnabled: notifications,
            themeID: themeID
        )
    }

    static func starsTotal(userDefaults: UserDefaults = .standard) -> Int {
        userDefaults.object(forKey: starsTotalKey) as? Int ?? 0
    }

    static func setStarsTotal(_ value: Int, userDefaults: UserDefaults = .standard) {
        userDefaults.set(max(0, value), forKey: starsTotalKey)
    }
}


