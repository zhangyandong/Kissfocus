import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// A horizontal ruler-style scrubber to adjust minutes by dragging left/right.
/// Designed for "kid-friendly" quick adjustment before starting a timer.
struct DurationRulerScrubber: View {
    let minutes: Int
    let range: ClosedRange<Int>
    let tint: Color
    let enabled: Bool
    let onChange: (Int) -> Void

    private let pixelsPerMinute: CGFloat = 14
    private let majorTickEvery: Int = 5

    @State private var dragStartMinutes: Int?
    @State private var lastCommittedMinutes: Int?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let baselineY = size.height * 0.58

                    // baseline
                    var base = Path()
                    base.move(to: CGPoint(x: 0, y: baselineY))
                    base.addLine(to: CGPoint(x: size.width, y: baselineY))
                    context.stroke(base, with: .color(.white.opacity(0.55)), lineWidth: 3)

                    // ticks around current minutes
                    let current = max(range.lowerBound, min(range.upperBound, minutes))
                    let visibleMinutes = Int((size.width / pixelsPerMinute).rounded(.up)) + 6
                    let start = max(range.lowerBound, current - visibleMinutes)
                    let end = min(range.upperBound, current + visibleMinutes)

                    for m in start...end {
                        let dx = CGFloat(m - current) * pixelsPerMinute
                        let x = center.x + dx
                        guard x > -20 && x < size.width + 20 else { continue }

                        let isMajor = (m % majorTickEvery == 0)
                        let tickH: CGFloat = isMajor ? 22 : 10
                        let tickW: CGFloat = isMajor ? 3 : 2
                        let opacity: Double = isMajor ? 0.95 : 0.65

                        var tick = Path()
                        tick.move(to: CGPoint(x: x, y: baselineY))
                        tick.addLine(to: CGPoint(x: x, y: baselineY - tickH))
                        context.stroke(tick, with: .color(.white.opacity(opacity)), lineWidth: tickW)
                    }
                }

                // center indicator (triangle + tall tick)
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(.white.opacity(0.95))
                        .frame(width: 4, height: 34)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 4)

                    Image(systemName: "triangle.fill")
                        .font(.system(size: 12, weight: .black))
                        .foregroundStyle(.white.opacity(0.95))
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 4)
                }
                .offset(y: 10)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard enabled else { return }
                        if dragStartMinutes == nil {
                            dragStartMinutes = minutes
                            lastCommittedMinutes = minutes
                        }

                        let start = dragStartMinutes ?? minutes
                        let delta = Int((value.translation.width / pixelsPerMinute).rounded())
                        // Match the common "ruler" mental model: drag right to decrease, drag left to increase.
                        let proposed = max(range.lowerBound, min(range.upperBound, start - delta))

                        if proposed != lastCommittedMinutes {
                            lastCommittedMinutes = proposed
#if canImport(UIKit)
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
#endif
                            onChange(proposed)
                        }
                    }
                    .onEnded { _ in
                        dragStartMinutes = nil
                        lastCommittedMinutes = nil
                    }
            )
            .overlay {
                if !enabled {
                    Rectangle()
                        .fill(.black.opacity(0.0001))
                        .allowsHitTesting(false)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("调整时长")
            .accessibilityValue("\(minutes) 分钟")
        }
        .frame(height: 84)
        .opacity(enabled ? 1.0 : 0.35)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.85).ignoresSafeArea()
        DurationRulerScrubber(
            minutes: 10,
            range: 1...60,
            tint: .orange,
            enabled: true
        ) { _ in }
        .padding()
    }
}

