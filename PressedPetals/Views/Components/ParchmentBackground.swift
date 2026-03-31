import SwiftUI

/// Full-screen parchment background with subtle grain texture.
struct ParchmentBackground: View {
    var body: some View {
        ZStack {
            Color.parchment
                .ignoresSafeArea()

            // Grain overlay using a canvas pattern
            Canvas { context, size in
                for _ in 0..<800 {
                    let x = CGFloat.random(in: 0...size.width)
                    let y = CGFloat.random(in: 0...size.height)
                    let opacity = Double.random(in: 0.02...0.06)
                    let dotSize = CGFloat.random(in: 0.5...1.5)
                    context.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: dotSize, height: dotSize)),
                        with: .color(.deepBrown.opacity(opacity))
                    )
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

/// View modifier for applying parchment background.
extension View {
    func parchmentBackground() -> some View {
        self.background(ParchmentBackground())
    }
}
