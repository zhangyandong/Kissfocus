import SwiftUI
import WidgetKit

struct KissfocusEntry: TimelineEntry {
    let date: Date
    let state: SharedTimerState?
}

struct KissfocusProvider: TimelineProvider {
    func placeholder(in context: Context) -> KissfocusEntry {
        KissfocusEntry(
            date: Date(),
            state: SharedTimerState(
                phaseID: "focus",
                phaseTitle: "专注",
                phaseSystemImage: "sun.max.fill",
                isRunning: true,
                endDate: Date().addingTimeInterval(10 * 60),
                remainingSeconds: 10 * 60
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (KissfocusEntry) -> Void) {
        completion(KissfocusEntry(date: Date(), state: SharedTimerStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KissfocusEntry>) -> Void) {
        let now = Date()
        let state = SharedTimerStore.load()
        // Refresh relatively often while running so phase changes propagate.
        let next = Calendar.current.date(byAdding: .minute, value: 5, to: now) ?? now.addingTimeInterval(300)
        completion(Timeline(entries: [KissfocusEntry(date: now, state: state)], policy: .after(next)))
    }
}

struct KissfocusWidget: Widget {
    let kind: String = "KissfocusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KissfocusProvider()) { entry in
            KissfocusWidgetView(entry: entry)
        }
        .configurationDisplayName("Kissfocus")
        .description("显示当前阶段与剩余时间")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

struct KissfocusWidgetView: View {
    let entry: KissfocusEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let s = entry.state
        switch family {
        case .accessoryInline:
            inline(s)
        case .accessoryCircular:
            circular(s)
        case .accessoryRectangular:
            rectangular(s)
        default:
            normal(s)
        }
    }

    private func inline(_ s: SharedTimerState?) -> some View {
        HStack(spacing: 6) {
            Image(systemName: s?.phaseSystemImage ?? "timer")
            if let s, s.isRunning, let end = s.endDate {
                Text(end, style: .timer)
                    .monospacedDigit()
            } else {
                Text(pausedText(s))
                    .monospacedDigit()
            }
        }
    }

    private func circular(_ s: SharedTimerState?) -> some View {
        ZStack {
            Image(systemName: s?.phaseSystemImage ?? "timer")
            VStack {
                Spacer()
                if let s, s.isRunning, let end = s.endDate {
                    Text(end, style: .timer)
                        .font(.caption2)
                        .monospacedDigit()
                } else {
                    Text(pausedText(s))
                        .font(.caption2)
                        .monospacedDigit()
                }
            }
        }
    }

    private func rectangular(_ s: SharedTimerState?) -> some View {
        HStack(spacing: 8) {
            Image(systemName: s?.phaseSystemImage ?? "timer")
            VStack(alignment: .leading, spacing: 2) {
                Text(s?.phaseTitle ?? "Kissfocus")
                    .font(.headline)
                if let s, s.isRunning, let end = s.endDate {
                    Text(end, style: .timer)
                        .font(.caption)
                        .monospacedDigit()
                } else {
                    Text(pausedText(s))
                        .font(.caption)
                        .monospacedDigit()
                }
            }
            Spacer()
        }
    }

    private func normal(_ s: SharedTimerState?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(s?.phaseTitle ?? "Kissfocus", systemImage: s?.phaseSystemImage ?? "timer")
                    .font(.headline)
                Spacer()
            }

            if let s, s.isRunning, let end = s.endDate {
                Text(end, style: .timer)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .monospacedDigit()
            } else {
                Text(pausedText(s))
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .monospacedDigit()
            }

            Spacer()
        }
        .padding()
    }

    private func pausedText(_ s: SharedTimerState?) -> String {
        let sec = max(0, s?.remainingSeconds ?? 0)
        let m = sec / 60
        let r = sec % 60
        return String(format: "%02d:%02d", m, r)
    }
}

