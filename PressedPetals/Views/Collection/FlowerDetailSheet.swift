import SwiftUI

struct FlowerDetailSheet: View {
    let flower: Flower
    @Environment(\.dismiss) private var dismiss

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, yyyy"
        return f
    }

    var body: some View {
        VStack(spacing: 24) {
            // Drag indicator
            Capsule()
                .fill(Color.deepBrown.opacity(0.2))
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            // Flower illustration
            PaperCard {
                VStack {
                    Image(systemName: "camera.macro")
                        .font(.system(size: 72))
                        .foregroundStyle(flower.isUnlocked ? .terracotta : .fadedGold.opacity(0.3))
                        .padding(32)
                }
            }
            .frame(width: 180, height: 180)

            // Name
            Text(flower.name)
                .font(.botanicalDisplay(28))
                .foregroundStyle(.olive)

            Text(flower.latinName)
                .font(.botanicalItalic(16))
                .foregroundStyle(.sage)

            // Rarity badge
            HStack(spacing: 6) {
                Circle()
                    .fill(rarityColor)
                    .frame(width: 8, height: 8)
                Text(flower.rarity.label)
                    .font(.botanicalBody(14))
                    .foregroundStyle(.olive)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(Capsule().fill(rarityColor.opacity(0.1)))

            // How to earn
            VStack(spacing: 4) {
                Text(flower.isUnlocked ? "Earned by" : "How to earn")
                    .font(.botanicalBody(12))
                    .foregroundStyle(.deepBrown.opacity(0.5))
                Text(flower.unlockDescription)
                    .font(.botanicalBody(15))
                    .foregroundStyle(.olive)
                    .multilineTextAlignment(.center)
            }

            // Unlock date
            if flower.isUnlocked, let date = flower.dateUnlocked {
                Text("Collected on \(dateFormatter.string(from: date))")
                    .font(.botanicalItalic(13))
                    .foregroundStyle(.deepBrown.opacity(0.5))
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .parchmentBackground()
    }

    private var rarityColor: Color {
        switch flower.rarity {
        case .common: .sage
        case .uncommon: .olive
        case .rare: .terracotta
        case .epic: .deepBrown
        case .legendary: .fadedGold
        }
    }
}
