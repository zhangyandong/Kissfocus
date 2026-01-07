import SwiftUI

struct ThemeDecorationsView: View {
    let theme: AppTheme
    let accent: Color
    let accentKey: String

    @Environment(\.scenePhase) private var scenePhase
    @State private var animate = false

    var body: some View {
        GeometryReader { proxy in
            switch theme {
            case .candy:
                candy(proxy: proxy)
            case .space:
                space(proxy: proxy)
            case .forest:
                forest(proxy: proxy)
            }
        }
        .onAppear { restartAnimation() }
        .onChange(of: scenePhase) { _, newValue in
            if newValue == .active {
                restartAnimation()
            }
        }
        .onChange(of: theme) { _, _ in
            restartAnimation()
        }
        .onChange(of: accentKey) { _, _ in
            restartAnimation()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func restartAnimation() {
        // SwiftUI's repeatForever animations can get paused/removed across lifecycle transitions
        // (e.g. backgrounding). If `animate` stays true, they may not restart. Force a retrigger.
        animate = false
        DispatchQueue.main.async {
            animate = true
        }
    }

    private func candy(proxy: GeometryProxy) -> some View {
        ZStack {
            ForEach(0..<18, id: \.self) { i in
                let seed = CGFloat((i * 41) % 101) / 100.0
                let size = 18 + seed * 42
                let x = seed * proxy.size.width
                let y = (CGFloat((i * 73) % 101) / 100.0) * proxy.size.height
                let drift = 30 + seed * 50
                let delay = Double(seed) * 0.6

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                accent.opacity(0.22),
                                Color.white.opacity(0.08),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
                    .blur(radius: 0.5)
                    .position(x: x, y: y)
                    .offset(y: animate ? -drift : drift)
                    .animation(.easeInOut(duration: 5.5 + Double(seed) * 3).repeatForever(autoreverses: true).delay(delay), value: animate)
            }
        }
        .opacity(0.55)
    }

    private func space(proxy: GeometryProxy) -> some View {
        ZStack {
            ForEach(0..<34, id: \.self) { i in
                let seed = CGFloat((i * 29) % 101) / 100.0
                let size = 1 + seed * 2.8
                let x = seed * proxy.size.width
                let y = (CGFloat((i * 67) % 101) / 100.0) * proxy.size.height
                let twinkle = 0.25 + seed * 0.6
                let delay = Double(seed) * 1.2

                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: size, height: size)
                    .position(x: x, y: y)
                    .opacity(animate ? twinkle : 1.0)
                    .animation(.easeInOut(duration: 2.5 + Double(seed) * 2.2).repeatForever(autoreverses: true).delay(delay), value: animate)
            }

            ForEach(0..<10, id: \.self) { i in
                let seed = CGFloat((i * 47) % 101) / 100.0
                let len = 60 + seed * 140
                let thickness = 1.0 + seed * 1.2
                let x = (CGFloat((i * 83) % 101) / 100.0) * proxy.size.width
                let y = seed * proxy.size.height
                let drift = 16 + seed * 32

                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(accent.opacity(0.18))
                    .frame(width: len, height: thickness)
                    .rotationEffect(.degrees(-20))
                    .position(x: x, y: y)
                    .offset(x: animate ? drift : -drift)
                    .animation(.easeInOut(duration: 6 + Double(seed) * 3).repeatForever(autoreverses: true), value: animate)
            }
        }
        .opacity(0.45)
    }

    private func forest(proxy: GeometryProxy) -> some View {
        ZStack {
            ForEach(0..<16, id: \.self) { i in
                let seed = CGFloat((i * 31) % 101) / 100.0
                let size = 16 + seed * 26
                let x = seed * proxy.size.width
                let y = (CGFloat((i * 79) % 101) / 100.0) * proxy.size.height
                let drift = 18 + seed * 30
                let rotate = Double(seed * 24 + 8)
                let delay = Double(seed) * 0.4

                Image(systemName: "leaf.fill")
                    .font(.system(size: size, weight: .black))
                    .foregroundStyle(accent.opacity(0.18))
                    .position(x: x, y: y)
                    .rotationEffect(.degrees(animate ? rotate : -rotate))
                    .offset(y: animate ? -drift : drift)
                    .animation(.easeInOut(duration: 5 + Double(seed) * 2.6).repeatForever(autoreverses: true).delay(delay), value: animate)
            }
        }
        .opacity(0.50)
    }
}


