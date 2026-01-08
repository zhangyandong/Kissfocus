import SwiftUI

struct ProgressRingView: View {
    let progress: Double
    let tint: Color
    private let ringLineWidth: CGFloat = 22

    var body: some View {
        ZStack {
            // soft ambient glow
            Circle()
                .fill(tint.opacity(0.12))
                .blur(radius: 22)
                .scaleEffect(0.98)

            Circle()
                .stroke(tint.opacity(0.18), style: StrokeStyle(lineWidth: ringLineWidth, lineCap: .round))

            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(tint, style: StrokeStyle(lineWidth: ringLineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.35, dampingFraction: 0.9), value: progress)
                .shadow(color: tint.opacity(0.55), radius: 10, x: 0, y: 0)
                .shadow(color: .black.opacity(0.22), radius: 10, x: 0, y: 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("进度")
        .accessibilityValue("\(Int(progress * 100))%")
    }
}


