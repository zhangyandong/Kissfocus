import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// iOS classic "slide to unlock" style confirmation control.
/// Drag the knob to the end to confirm the action; otherwise it snaps back.
struct SlideToResetControl: View {
    let title: String
    let enabled: Bool
    let onConfirm: () -> Void

    @State private var knobOffset: CGFloat = 0
    @State private var didHaptic = false

    var body: some View {
        GeometryReader { proxy in
            let h: CGFloat = 56
            let w = proxy.size.width
            let padding: CGFloat = 6
            let knobSize = h - padding * 2
            let maxOffset = max(0, w - padding * 2 - knobSize)
            let progress = maxOffset > 0 ? (knobOffset / maxOffset) : 0
            let progressD = Double(progress)

            ZStack {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .opacity(0.85)

                Capsule()
                    .strokeBorder(.white.opacity(0.10), lineWidth: 1)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.12), .clear, .white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(enabled ? 1.0 : 0.35)
                    .allowsHitTesting(false)

                // hint text
                Group {
                    Text(title)
                }
                .font(Font.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
                .opacity(enabled ? (1.0 - progressD * 0.9) : 0.35)

                // subtle chevrons on the right
                HStack(spacing: 4) {
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(Font.system(size: 12, weight: .black))
                        .foregroundStyle(.white.opacity(0.18))
                    Image(systemName: "chevron.right")
                        .font(Font.system(size: 12, weight: .black))
                        .foregroundStyle(.white.opacity(0.12))
                    Image(systemName: "chevron.right")
                        .font(Font.system(size: 12, weight: .black))
                        .foregroundStyle(.white.opacity(0.08))
                }
                .padding(.horizontal, 16)
                .allowsHitTesting(false)

                // knob
                HStack {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                        Circle()
                            .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                        Image(systemName: "arrow.right")
                            .font(Font.system(size: 16, weight: .black))
                            .foregroundStyle(.primary)
                    }
                    .frame(width: knobSize, height: knobSize)
                    .offset(x: knobOffset + padding)
                    .shadow(color: .black.opacity(0.20), radius: 10, x: 0, y: 6)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                guard enabled else { return }
                                let x = max(0, min(maxOffset, value.translation.width))
                                knobOffset = x

                                if progressD > 0.85, !didHaptic {
                                    didHaptic = true
#if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
#endif
                                } else if progressD < 0.75 {
                                    didHaptic = false
                                }
                            }
                            .onEnded { _ in
                                guard enabled else {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                        knobOffset = 0
                                    }
                                    return
                                }

                                if progressD > 0.92 {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                        knobOffset = maxOffset
                                    }
#if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
#endif
                                    onConfirm()
                                    // reset for next time
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                            knobOffset = 0
                                        }
                                        didHaptic = false
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                        knobOffset = 0
                                    }
                                    didHaptic = false
                                }
                            }
                    )
                    Spacer()
                }
            }
        }
        .frame(height: 56)
        .opacity(enabled ? 1.0 : 0.55)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityHint(enabled ? "向右滑动以确认" : "当前不可用")
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.85).ignoresSafeArea()
        VStack(spacing: 16) {
            SlideToResetControl(title: "滑动重新来", enabled: true) { }
                .frame(maxWidth: 320)
            SlideToResetControl(title: "滑动重新来", enabled: false) { }
                .frame(maxWidth: 320)
        }
    }
}

