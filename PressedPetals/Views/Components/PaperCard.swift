import SwiftUI

/// A card with torn/deckled paper edges and parchment texture.
struct PaperCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(
                ZStack {
                    // Base paper color
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.cream)

                    // Subtle paper grain noise overlay
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.parchment.opacity(0.3))
                        .blendMode(.multiply)
                }
            )
            .clipShape(TornEdgeShape())
            .shadow(color: .deepBrown.opacity(0.15), radius: 4, x: 0, y: 2)
    }
}

/// A shape with irregular torn-paper edges.
struct TornEdgeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let amplitude: CGFloat = 3
        let frequency: CGFloat = 12

        // Top edge — slightly wavy
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        for x in stride(from: rect.minX, through: rect.maxX, by: 2) {
            let normalizedX = x / rect.width
            let y = rect.minY + sin(normalizedX * frequency) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Right edge
        for y in stride(from: rect.minY, through: rect.maxY, by: 2) {
            let normalizedY = y / rect.height
            let x = rect.maxX + cos(normalizedY * frequency * 1.3) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Bottom edge — more torn
        for x in stride(from: rect.maxX, through: rect.minX, by: -2) {
            let normalizedX = x / rect.width
            let y = rect.maxY + sin(normalizedX * frequency * 1.5 + 2) * (amplitude * 1.5)
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Left edge
        for y in stride(from: rect.maxY, through: rect.minY, by: -2) {
            let normalizedY = y / rect.height
            let x = rect.minX + cos(normalizedY * frequency * 0.9 + 1) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.closeSubpath()
        return path
    }
}

#Preview {
    PaperCard {
        VStack {
            Text("Morning Glory")
                .font(.botanicalDisplay(24))
                .foregroundStyle(.olive)
            Text("Ipomoea purpurea")
                .font(.botanicalItalic(14))
                .foregroundStyle(.sage)
        }
        .padding(24)
    }
    .padding()
    .background(Color.parchment)
}
