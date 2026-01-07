import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case candy
    case space
    case forest

    var id: String { rawValue }

    var title: String {
        switch self {
        case .candy: return "糖果乐园"
        case .space: return "太空探险"
        case .forest: return "森林朋友"
        }
    }

    var icon: String {
        switch self {
        case .candy: return "sparkles"
        case .space: return "paperplane.fill"
        case .forest: return "leaf.fill"
        }
    }

    func baseGradient(phaseTint: Color) -> LinearGradient {
        switch self {
        case .candy:
            return LinearGradient(
                colors: [
                    phaseTint.opacity(0.45),
                    Color(red: 1.0, green: 0.55, blue: 0.85).opacity(0.20),
                    Color.black.opacity(0.90),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .space:
            return LinearGradient(
                colors: [
                    Color(red: 0.30, green: 0.35, blue: 1.00).opacity(0.35),
                    phaseTint.opacity(0.18),
                    Color.black.opacity(0.95),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .forest:
            return LinearGradient(
                colors: [
                    Color(red: 0.20, green: 0.80, blue: 0.55).opacity(0.30),
                    phaseTint.opacity(0.18),
                    Color.black.opacity(0.92),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var overlayMaterialOpacity: Double {
        switch self {
        case .candy: return 0.16
        case .space: return 0.10
        case .forest: return 0.14
        }
    }

    var mascotSymbol: String {
        switch self {
        case .candy: return "face.smiling.fill"
        case .space: return "sparkles"
        case .forest: return "ladybug.fill"
        }
    }

    static func from(id: String) -> AppTheme {
        AppTheme(rawValue: id) ?? .candy
    }
}


