import SwiftUI
import WidgetKit

#if canImport(ActivityKit)
import ActivityKit

struct KissfocusLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroActivityAttributes.self) { context in
            // Lock screen / banner
            HStack(spacing: 10) {
                Image(systemName: context.state.phaseSystemImage)
                    .font(.system(size: 18, weight: .black))
                VStack(alignment: .leading, spacing: 2) {
                    Text(context.state.phaseTitle)
                        .font(.headline)
                    if context.state.isRunning, let end = context.state.endDate {
                        Text(end, style: .timer)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .monospacedDigit()
                    } else {
                        Text(pausedText(context.state.remainingSeconds))
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .monospacedDigit()
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: context.state.phaseSystemImage)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.phaseTitle)
                        .font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isRunning, let end = context.state.endDate {
                        Text(end, style: .timer)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .monospacedDigit()
                    } else {
                        Text(pausedText(context.state.remainingSeconds))
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .monospacedDigit()
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.phaseSystemImage)
            } compactTrailing: {
                if context.state.isRunning, let end = context.state.endDate {
                    Text(end, style: .timer)
                        .font(.caption2)
                        .monospacedDigit()
                } else {
                    Text(shortPaused(context.state.remainingSeconds))
                        .font(.caption2)
                        .monospacedDigit()
                }
            } minimal: {
                Image(systemName: context.state.phaseSystemImage)
            }
        }
    }

    private func pausedText(_ sec: Int?) -> String {
        let s = max(0, sec ?? 0)
        let m = s / 60
        let r = s % 60
        return String(format: "%02d:%02d", m, r)
    }

    private func shortPaused(_ sec: Int?) -> String {
        let s = max(0, sec ?? 0)
        let m = s / 60
        return "\(m)m"
    }
}
#else
struct KissfocusLiveActivity: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "KissfocusLiveActivityFallback", provider: KissfocusProvider()) { _ in
            Text("Kissfocus")
        }
        .supportedFamilies([.systemSmall])
    }
}
#endif

