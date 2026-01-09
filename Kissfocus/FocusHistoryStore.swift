import Foundation

struct FocusEvent: Identifiable, Codable, Hashable {
    enum Kind: String, Codable, Hashable {
        case focusComplete
        case taskDone
        case stickerPurchase
        case stickerUnlocked
    }

    var id: String
    var date: Date
    var kind: Kind

    // Optional payload
    var minutes: Int?
    var starsAdded: Int?
    var taskID: String?
    var stickerID: String?

    init(
        id: String = UUID().uuidString,
        date: Date = Date(),
        kind: Kind,
        minutes: Int? = nil,
        starsAdded: Int? = nil,
        taskID: String? = nil,
        stickerID: String? = nil
    ) {
        self.id = id
        self.date = date
        self.kind = kind
        self.minutes = minutes
        self.starsAdded = starsAdded
        self.taskID = taskID
        self.stickerID = stickerID
    }
}

enum FocusHistoryStore {
    static func events(userDefaults: UserDefaults = .standard) -> [FocusEvent] {
        guard let data = userDefaults.data(forKey: KissfocusSettings.focusEventsKey) else {
            return []
        }
        do {
            return try JSONDecoder().decode([FocusEvent].self, from: data)
        } catch {
            return []
        }
    }

    static func append(_ event: FocusEvent, userDefaults: UserDefaults = .standard, maxCount: Int = 2000) {
        var all = events(userDefaults: userDefaults)
        all.append(event)
        if all.count > maxCount {
            all.removeFirst(all.count - maxCount)
        }
        do {
            let data = try JSONEncoder().encode(all)
            userDefaults.set(data, forKey: KissfocusSettings.focusEventsKey)
        } catch {
            // ignore
        }
    }

    static func todaySummary(now: Date = Date(), userDefaults: UserDefaults = .standard) -> (starsEarned: Int, focusRounds: Int, focusMinutes: Int) {
        let cal = Calendar.current
        let dayStart = cal.startOfDay(for: now)
        let nextDay = cal.date(byAdding: .day, value: 1, to: dayStart) ?? now

        let todays = events(userDefaults: userDefaults).filter { $0.date >= dayStart && $0.date < nextDay }
        // Stars earned should not go down when spending stars.
        let stars = todays.reduce(0) { $0 + max(0, ($1.starsAdded ?? 0)) }
        let focusRounds = todays.filter { $0.kind == .focusComplete }.count
        let focusMinutes = todays.filter { $0.kind == .focusComplete }.reduce(0) { $0 + ($1.minutes ?? 0) }
        return (stars, focusRounds, focusMinutes)
    }

    static func currentStreak(now: Date = Date(), userDefaults: UserDefaults = .standard) -> Int {
        let cal = Calendar.current
        let focusDays = Set(
            events(userDefaults: userDefaults)
                .filter { $0.kind == .focusComplete }
                .map { cal.startOfDay(for: $0.date) }
        )
        guard !focusDays.isEmpty else { return 0 }

        var streak = 0
        var day = cal.startOfDay(for: now)
        while focusDays.contains(day) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return streak
    }

    static func last7DaysSeries(now: Date = Date(), userDefaults: UserDefaults = .standard) -> [(day: Date, focusMinutes: Int, focusRounds: Int, starsEarned: Int)] {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: now)
        let days: [Date] = (0..<7).compactMap { cal.date(byAdding: .day, value: -$0, to: todayStart) }.reversed()

        let all = events(userDefaults: userDefaults)
        return days.map { dayStart in
            let next = cal.date(byAdding: .day, value: 1, to: dayStart) ?? now
            let slice = all.filter { $0.date >= dayStart && $0.date < next }
            let focusRounds = slice.filter { $0.kind == .focusComplete }.count
            let focusMinutes = slice.filter { $0.kind == .focusComplete }.reduce(0) { $0 + ($1.minutes ?? 0) }
            let starsEarned = slice.reduce(0) { $0 + max(0, ($1.starsAdded ?? 0)) }
            return (dayStart, focusMinutes, focusRounds, starsEarned)
        }
    }

    static func mostUsedFocusMinutes(userDefaults: UserDefaults = .standard) -> Int? {
        let minutes = events(userDefaults: userDefaults)
            .filter { $0.kind == .focusComplete }
            .compactMap { $0.minutes }
        guard !minutes.isEmpty else { return nil }
        var counts: [Int: Int] = [:]
        for m in minutes { counts[m, default: 0] += 1 }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    static func recentEvents(limit: Int = 30, userDefaults: UserDefaults = .standard) -> [FocusEvent] {
        events(userDefaults: userDefaults)
            .sorted { $0.date > $1.date }
            .prefix(max(0, limit))
            .map { $0 }
    }
}

