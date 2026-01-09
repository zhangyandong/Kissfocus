import SwiftUI

struct StatsView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage(KissfocusSettings.dailyGoalStarsKey) private var dailyGoalStars: Int = 5
    @AppStorage(KissfocusSettings.dailyGoalRoundsKey) private var dailyGoalRounds: Int = 4

    var body: some View {
        let today = FocusHistoryStore.todaySummary()
        let streak = FocusHistoryStore.currentStreak()
        let series = FocusHistoryStore.last7DaysSeries()
        let mostUsed = FocusHistoryStore.mostUsedFocusMinutes()
        let totalRounds = series.reduce(0) { $0 + $1.focusRounds }
        let totalMinutes = series.reduce(0) { $0 + $1.focusMinutes }
        let recent = FocusHistoryStore.recentEvents(limit: 25)

        return NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    statCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("今天")
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                Text("\(today.focusRounds)/\(dailyGoalRounds) 轮 · \(today.starsEarned)/\(dailyGoalStars) ⭐︎")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 6) {
                                Text("连胜")
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                Text("\(streak) 天")
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                            }
                        }
                    }

                    statCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("本周专注（分钟）")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                            weekBars(series: series)
                            HStack {
                                Text("总计 \(totalMinutes) 分钟 · \(totalRounds) 轮")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                if let mostUsed {
                                    Text("最常用 \(mostUsed) 分钟")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    statCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("奖励记录")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))

                            if recent.isEmpty {
                                Text("还没有记录～")
                                    .foregroundStyle(.secondary)
                            } else {
                                VStack(spacing: 10) {
                                    ForEach(recent) { e in
                                        HStack(spacing: 10) {
                                            Image(systemName: eventIcon(e))
                                                .font(.system(size: 16, weight: .black))
                                                .foregroundStyle(.secondary)
                                                .frame(width: 24)

                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(eventTitle(e))
                                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                                Text(eventSubtitle(e))
                                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                        }
                                        .padding(.vertical, 6)
                                        if e.id != recent.last?.id {
                                            Divider().opacity(0.35)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 20)
            }
            .navigationTitle("统计")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func statCard(@ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
        }
    }

    private func weekBars(series: [(day: Date, focusMinutes: Int, focusRounds: Int, starsEarned: Int)]) -> some View {
        let maxMinutes = max(1, series.map(\.focusMinutes).max() ?? 1)
        let cal = Calendar.current
        return HStack(alignment: .bottom, spacing: 10) {
            ForEach(Array(series.enumerated()), id: \.offset) { _, d in
                let h = CGFloat(d.focusMinutes) / CGFloat(maxMinutes)
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(.white.opacity(0.18))
                        .frame(width: 18, height: max(6, 70 * h))
                        .overlay {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(.white.opacity(0.10), lineWidth: 1)
                        }

                    Text(cal.shortWeekdaySymbols[cal.component(.weekday, from: d.day) - 1])
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }

    private func eventIcon(_ e: FocusEvent) -> String {
        switch e.kind {
        case .focusComplete:
            return "timer"
        case .taskDone:
            return "checkmark.circle.fill"
        case .stickerPurchase:
            return "cart.fill"
        case .stickerUnlocked:
            return "sparkles"
        }
    }

    private func eventTitle(_ e: FocusEvent) -> String {
        switch e.kind {
        case .focusComplete:
            let m = e.minutes ?? 0
            return m > 0 ? "完成专注 \(m) 分钟" : "完成专注"
        case .taskDone:
            return "完成任务"
        case .stickerPurchase:
            return "兑换贴纸"
        case .stickerUnlocked:
            return "解锁贴纸"
        }
    }

    private func eventSubtitle(_ e: FocusEvent) -> String {
        let df = DateFormatter()
        df.dateFormat = "MM/dd HH:mm"
        let time = df.string(from: e.date)
        var parts: [String] = [time]
        if let s = e.starsAdded, s != 0 {
            parts.append(s > 0 ? "+\(s)⭐︎" : "\(s)⭐︎")
        }
        if let stickerID = e.stickerID, let sticker = StickerCatalog.by(id: stickerID) {
            parts.append(sticker.name)
        }
        return parts.joined(separator: " · ")
    }
}

#Preview {
    StatsView()
}

