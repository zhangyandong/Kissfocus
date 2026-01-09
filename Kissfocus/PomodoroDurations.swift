import Foundation

struct PomodoroDurations: Codable, Hashable {
    var focusMinutes: Int
    var shortBreakMinutes: Int
    var longBreakMinutes: Int

    static let easy = PomodoroDurations(focusMinutes: 5, shortBreakMinutes: 2, longBreakMinutes: 8)
    static let normal = PomodoroDurations(focusMinutes: 10, shortBreakMinutes: 3, longBreakMinutes: 10)
    static let challenge = PomodoroDurations(focusMinutes: 15, shortBreakMinutes: 5, longBreakMinutes: 15)
}

