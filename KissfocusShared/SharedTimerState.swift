import Foundation

public struct SharedTimerState: Codable, Hashable {
    public var phaseID: String
    public var phaseTitle: String
    public var phaseSystemImage: String

    public var isRunning: Bool
    public var endDate: Date?
    public var remainingSeconds: Int?

    public var updatedAt: Date

    public init(
        phaseID: String,
        phaseTitle: String,
        phaseSystemImage: String,
        isRunning: Bool,
        endDate: Date?,
        remainingSeconds: Int?,
        updatedAt: Date = Date()
    ) {
        self.phaseID = phaseID
        self.phaseTitle = phaseTitle
        self.phaseSystemImage = phaseSystemImage
        self.isRunning = isRunning
        self.endDate = endDate
        self.remainingSeconds = remainingSeconds
        self.updatedAt = updatedAt
    }
}

public enum SharedTimerStore {
    // NOTE: this requires entitlements on both app + widget targets.
    public static let appGroupID = "group.cn.tiger-sec.Kissfocus"
    public static let stateKey = "kissfocus.shared.timerState"

    private static func defaults() -> UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    public static func load() -> SharedTimerState? {
        guard let data = defaults()?.data(forKey: stateKey) else { return nil }
        return try? JSONDecoder().decode(SharedTimerState.self, from: data)
    }

    public static func save(_ state: SharedTimerState) {
        guard let d = defaults() else { return }
        if let data = try? JSONEncoder().encode(state) {
            d.set(data, forKey: stateKey)
        }
    }
}

