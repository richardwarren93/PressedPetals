import SwiftUI

/// Animated streak banner with leaf motif.
struct StreakBanner: View {
    let streakCount: Int
    @State private var leafScale: CGFloat = 0.8

    var body: some View {
        PaperCard {
            HStack(spacing: 16) {
                // Streak leaf icon
                ZStack {
                    Circle()
                        .fill(Color.sage.opacity(0.15))
                        .frame(width: 56, height: 56)

                    Image(systemName: streakCount >= 30 ? "flame.fill" : "leaf.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(streakCount >= 30 ? .terracotta : .sage)
                        .scaleEffect(leafScale)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(streakCount) Day Streak")
                        .font(.botanicalDisplay(20))
                        .foregroundStyle(.olive)

                    Text(streakMessage)
                        .font(.botanicalItalic(13))
                        .foregroundStyle(.deepBrown.opacity(0.6))

                    // Milestone dots
                    HStack(spacing: 4) {
                        ForEach([7, 14, 30, 60, 100], id: \.self) { milestone in
                            Circle()
                                .fill(streakCount >= milestone ? Color.sage : Color.parchment)
                                .frame(width: 8, height: 8)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.sage.opacity(0.3), lineWidth: 0.5)
                                )
                        }
                        Text("→ 100")
                            .font(.system(size: 9))
                            .foregroundStyle(.deepBrown.opacity(0.4))
                    }
                }

                Spacer()
            }
            .padding(16)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                leafScale = 1.0
            }
        }
    }

    private var streakMessage: String {
        switch streakCount {
        case 1...6: "Keep going! 7-day streak earns a Poppy"
        case 7...13: "Amazing! Next milestone: 14 days"
        case 14...29: "On fire! 30-day streak earns a Peony"
        case 30...59: "Incredible dedication!"
        case 60...99: "Almost legendary! 100 days for Cherry Blossom"
        default: "Legendary reader!"
        }
    }
}
