import SwiftUI
import SwiftData

struct CollectionView: View {
    @Query(sort: \Flower.rarityRaw) private var flowers: [Flower]
    @State private var selectedFlower: Flower?

    private var unlockedCount: Int { flowers.filter(\.isUnlocked).count }

    private var groupedByRarity: [(FlowerRarity, [Flower])] {
        let grouped = Dictionary(grouping: flowers) { $0.rarity }
        return FlowerRarity.allCases.compactMap { rarity in
            guard let items = grouped[rarity], !items.isEmpty else { return nil }
            return (rarity, items)
        }
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Collection progress
                    PaperCard {
                        VStack(spacing: 8) {
                            Text("\(unlockedCount) of \(flowers.count)")
                                .font(.botanicalDisplay(24))
                                .foregroundStyle(.olive)
                            Text("Botanicals Collected")
                                .font(.botanicalItalic(14))
                                .foregroundStyle(.deepBrown.opacity(0.6))

                            // Progress bar
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color.parchment)
                                    Capsule()
                                        .fill(Color.sage)
                                        .frame(width: geo.size.width * (flowers.isEmpty ? 0 : Double(unlockedCount) / Double(flowers.count)))
                                }
                            }
                            .frame(height: 6)
                            .padding(.horizontal, 8)
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 16)

                    // Flowers by rarity
                    ForEach(groupedByRarity, id: \.0) { rarity, items in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(colorForRarity(rarity))
                                    .frame(width: 8, height: 8)
                                Text(rarity.label)
                                    .font(.botanicalDisplay(18))
                                    .foregroundStyle(.olive)
                                Spacer()
                                Text("\(items.filter(\.isUnlocked).count)/\(items.count)")
                                    .font(.botanicalBody(13))
                                    .foregroundStyle(.deepBrown.opacity(0.5))
                            }
                            .padding(.horizontal, 16)

                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(items) { flower in
                                    flowerTile(flower)
                                        .onTapGesture {
                                            selectedFlower = flower
                                        }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .parchmentBackground()
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Collection")
                        .font(.botanicalDisplay(22))
                        .foregroundStyle(.olive)
                }
            }
            .sheet(item: $selectedFlower) { flower in
                FlowerDetailSheet(flower: flower)
                    .presentationDetents([.medium])
            }
        }
    }

    private func flowerTile(_ flower: Flower) -> some View {
        PaperCard {
            VStack(spacing: 6) {
                Image(systemName: "camera.macro")
                    .font(.system(size: 28))
                    .foregroundStyle(flower.isUnlocked ? colorForRarity(flower.rarity) : .fadedGold.opacity(0.25))

                Text(flower.name)
                    .font(.botanicalBody(11))
                    .foregroundStyle(flower.isUnlocked ? .olive : .deepBrown.opacity(0.3))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
        }
        .opacity(flower.isUnlocked ? 1.0 : 0.6)
    }

    private func colorForRarity(_ rarity: FlowerRarity) -> Color {
        switch rarity {
        case .common: .sage
        case .uncommon: .olive
        case .rare: .terracotta
        case .epic: .deepBrown
        case .legendary: .fadedGold
        }
    }
}
