import SwiftUI

struct StarConfettiView: View {
    let count: Int
    let tint: Color

    @State private var animate = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(0..<max(0, count), id: \.self) { i in
                    let seed = CGFloat((i * 37) % 101) / 100.0
                    let angle = Angle.degrees(Double(seed * 320 + 20))
                    let radius = min(proxy.size.width, proxy.size.height) * (0.28 + seed * 0.35)
                    let x = CGFloat(cos(angle.radians)) * radius
                    let y = CGFloat(sin(angle.radians)) * radius
                    let delay = Double(seed) * 0.18
                    let size = 10 + seed * 16

                    Image(systemName: "star.fill")
                        .font(.system(size: size, weight: .bold))
                        .foregroundStyle(tint.opacity(0.95))
                        .shadow(color: tint.opacity(0.35), radius: 10, x: 0, y: 5)
                        .offset(x: animate ? x : 0, y: animate ? y : 0)
                        .rotationEffect(.degrees(animate ? Double(seed * 240) : 0))
                        .opacity(animate ? 0 : 1)
                        .animation(.easeOut(duration: 0.9).delay(delay), value: animate)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear { animate = true }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}


