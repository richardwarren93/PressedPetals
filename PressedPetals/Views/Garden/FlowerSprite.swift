import SwiftUI

/// A single flower in the garden, representing a finished book.
struct FlowerSprite: View {
    let book: Book
    let gardenSize: CGSize
    @State private var isAnimating = false

    // Deterministic position based on book properties
    private var position: CGPoint {
        if let x = book.gardenX, let y = book.gardenY {
            return CGPoint(x: x * gardenSize.width, y: y * gardenSize.height)
        }
        // Generate a stable position from title hash
        let hash = abs(book.title.hashValue)
        let x = CGFloat(hash % 1000) / 1000.0 * 0.8 + 0.1
        let y = CGFloat((hash / 1000) % 1000) / 1000.0 * 0.6 + 0.2
        return CGPoint(x: x * gardenSize.width, y: y * gardenSize.height)
    }

    // Deterministic flower symbol
    private var flowerSymbol: String {
        let symbols = ["camera.macro", "leaf.fill", "sparkle", "star.fill", "heart.fill"]
        return symbols[abs(book.title.hashValue) % symbols.count]
    }

    // Color based on reading speed or page count
    private var flowerColor: Color {
        let colors: [Color] = [.terracotta, .sage, Color.pink.opacity(0.7), Color.purple.opacity(0.6), .fadedGold]
        return colors[abs(book.author.hashValue) % colors.count]
    }

    // Size based on page count
    private var flowerSize: CGFloat {
        let base: CGFloat = 28
        let pageBonus = min(CGFloat(book.pageCount) / 500.0, 1.0) * 16
        return base + pageBonus
    }

    var body: some View {
        VStack(spacing: 2) {
            // Flower head
            Image(systemName: flowerSymbol)
                .font(.system(size: flowerSize))
                .foregroundStyle(flowerColor)
                .shadow(color: flowerColor.opacity(0.3), radius: 2)
                .scaleEffect(isAnimating ? 1.0 : 0.8)

            // Stem
            Rectangle()
                .fill(Color.sage.opacity(0.6))
                .frame(width: 2, height: 16)

            // Label
            Text(book.title)
                .font(.system(size: 8))
                .foregroundStyle(.olive.opacity(0.7))
                .lineLimit(1)
                .frame(maxWidth: 60)
        }
        .position(position)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(Double.random(in: 0...0.3))) {
                isAnimating = true
            }
        }
    }
}

/// A budding stem for books currently being read.
struct BuddingSprite: View {
    let book: Book
    let gardenSize: CGSize

    private var position: CGPoint {
        let hash = abs(book.title.hashValue)
        let x = CGFloat(hash % 1000) / 1000.0 * 0.8 + 0.1
        let y = CGFloat((hash / 1000) % 1000) / 1000.0 * 0.6 + 0.3
        return CGPoint(x: x * gardenSize.width, y: y * gardenSize.height)
    }

    var body: some View {
        VStack(spacing: 1) {
            // Bud
            Circle()
                .fill(Color.sage.opacity(0.4))
                .frame(width: 10, height: 10)

            // Stem
            Rectangle()
                .fill(Color.sage.opacity(0.3))
                .frame(width: 1.5, height: 12)

            Text(book.title)
                .font(.system(size: 7))
                .foregroundStyle(.olive.opacity(0.4))
                .lineLimit(1)
                .frame(maxWidth: 50)
        }
        .position(position)
    }
}
