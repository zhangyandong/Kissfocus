import SwiftUI

enum PomodoroPhase: String, CaseIterable, Identifiable {
    case focus
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus: return "专注"
        case .shortBreak: return "小休息"
        case .longBreak: return "大休息"
        }
    }

    var systemImage: String {
        switch self {
        case .focus: return "sun.max.fill"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak: return "leaf.fill"
        }
    }

    var tint: Color {
        switch self {
        case .focus: return Color(red: 1.0, green: 0.45, blue: 0.35)
        case .shortBreak: return Color(red: 0.25, green: 0.65, blue: 1.0)
        case .longBreak: return Color(red: 0.25, green: 0.8, blue: 0.55)
        }
    }

    var isFocus: Bool {
        self == .focus
    }
}


