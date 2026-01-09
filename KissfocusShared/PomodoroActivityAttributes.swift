import Foundation

#if canImport(ActivityKit)
import ActivityKit

public struct PomodoroActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var phaseTitle: String
        public var phaseSystemImage: String
        public var endDate: Date?
        public var remainingSeconds: Int?
        public var isRunning: Bool
    }

    public var id: String

    public init(id: String) {
        self.id = id
    }
}
#endif

