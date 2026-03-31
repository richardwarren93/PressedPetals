import SwiftUI
import SwiftData

struct GardenView: View {
    @Query(filter: #Predicate<Book> { $0.statusRaw == "Finished" }) private var finishedBooks: [Book]
    @Query(filter: #Predicate<Book> { $0.statusRaw == "Reading" }) private var readingBooks: [Book]
    @Query private var gardens: [Garden]

    private var garden: Garden? { gardens.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Garden level header
                    gardenHeader

                    // Garden canvas
                    gardenCanvas
                        .padding(.horizontal, 16)

                    // Level progress
                    if let garden, let nextLevel = garden.level.next {
                        levelProgressCard(garden: garden, nextLevel: nextLevel)
                            .padding(.horizontal, 16)
                    }

                    // Decorations
                    if let garden {
                        decorationsSection(garden: garden)
                            .padding(.horizontal, 16)
                    }

                    // Stats
                    statsCard
                        .padding(.horizontal, 16)
                }
                .padding(.bottom, 100)
            }
            .parchmentBackground()
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("My Garden")
                        .font(.botanicalDisplay(22))
                        .foregroundStyle(.olive)
                }
            }
        }
    }

    private var gardenHeader: some View {
        VStack(spacing: 4) {
            Text(garden?.level.name ?? "Windowsill")
                .font(.botanicalDisplay(20))
                .foregroundStyle(.olive)
            Text(garden?.level.description ?? "")
                .font(.botanicalItalic(13))
                .foregroundStyle(.deepBrown.opacity(0.6))
        }
        .padding(.top, 8)
    }

    private var gardenCanvas: some View {
        PaperCard {
            GeometryReader { geo in
                ZStack {
                    // Ground
                    Color.cream

                    // Grass/soil texture at bottom
                    VStack {
                        Spacer()
                        LinearGradient(
                            colors: [.sage.opacity(0.1), .sage.opacity(0.25)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: geo.size.height * 0.3)
                    }

                    // Budding stems (books in progress)
                    ForEach(readingBooks) { book in
                        BuddingSprite(book: book, gardenSize: geo.size)
                    }

                    // Planted flowers (finished books)
                    ForEach(finishedBooks) { book in
                        FlowerSprite(book: book, gardenSize: geo.size)
                    }

                    // Decorations
                    if let garden {
                        gardenDecorations(garden: garden, size: geo.size)
                    }

                    // Empty state
                    if finishedBooks.isEmpty && readingBooks.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "leaf")
                                .font(.system(size: 36))
                                .foregroundStyle(.sage.opacity(0.3))
                            Text("Finish a book to plant\nyour first flower")
                                .font(.botanicalItalic(14))
                                .foregroundStyle(.olive.opacity(0.5))
                                .multilineTextAlignment(.center)
                        }
                    }
                }
            }
            .frame(height: 360)
        }
    }

    @ViewBuilder
    private func gardenDecorations(garden: Garden, size: CGSize) -> some View {
        if garden.hasUnlockedBench {
            Image(systemName: "chair.lounge.fill")
                .font(.system(size: 20))
                .foregroundStyle(.deepBrown.opacity(0.4))
                .position(x: size.width * 0.85, y: size.height * 0.75)
        }
        if garden.hasUnlockedFountain {
            Image(systemName: "drop.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(.sage.opacity(0.5))
                .position(x: size.width * 0.5, y: size.height * 0.15)
        }
        if garden.hasUnlockedTrellis {
            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 18))
                .foregroundStyle(.deepBrown.opacity(0.3))
                .position(x: size.width * 0.12, y: size.height * 0.3)
        }
        if garden.hasUnlockedGazebo {
            Image(systemName: "house.fill")
                .font(.system(size: 24))
                .foregroundStyle(.fadedGold.opacity(0.5))
                .position(x: size.width * 0.88, y: size.height * 0.2)
        }
    }

    private func levelProgressCard(garden: Garden, nextLevel: GardenLevel) -> some View {
        PaperCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Next: \(nextLevel.name)")
                        .font(.botanicalBody(14))
                        .foregroundStyle(.olive)
                    Spacer()
                    Text("\(garden.totalBooksFinished)/\(nextLevel.booksRequired) books")
                        .font(.botanicalBody(12))
                        .foregroundStyle(.deepBrown.opacity(0.6))
                }

                // Vine-style progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.parchment)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.sage, .terracotta],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * garden.progressToNextLevel)
                    }
                }
                .frame(height: 8)
            }
            .padding(16)
        }
    }

    private func decorationsSection(garden: Garden) -> some View {
        PaperCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Garden Decorations")
                    .font(.botanicalDisplay(16))
                    .foregroundStyle(.olive)

                decoRow("Bench", icon: "chair.lounge.fill", unlocked: garden.hasUnlockedBench, req: "Finish 5 books")
                decoRow("Fountain", icon: "drop.circle.fill", unlocked: garden.hasUnlockedFountain, req: "Finish 10 books")
                decoRow("Trellis", icon: "square.grid.3x3.fill", unlocked: garden.hasUnlockedTrellis, req: "Finish 20 books")
                decoRow("Gazebo", icon: "house.fill", unlocked: garden.hasUnlockedGazebo, req: "Finish 35 books")
            }
            .padding(16)
        }
    }

    private func decoRow(_ name: String, icon: String, unlocked: Bool, req: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(unlocked ? .sage : .fadedGold.opacity(0.5))
                .frame(width: 24)

            Text(name)
                .font(.botanicalBody(14))
                .foregroundStyle(unlocked ? .olive : .deepBrown.opacity(0.4))

            Spacer()

            if unlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.sage)
            } else {
                Text(req)
                    .font(.botanicalItalic(11))
                    .foregroundStyle(.deepBrown.opacity(0.4))
            }
        }
    }

    private var statsCard: some View {
        PaperCard {
            HStack(spacing: 0) {
                statItem(value: "\(finishedBooks.count)", label: "Flowers")
                Divider().frame(height: 30).foregroundStyle(.parchment)
                statItem(value: "\(readingBooks.count)", label: "Budding")
                Divider().frame(height: 30).foregroundStyle(.parchment)
                let totalPages = finishedBooks.reduce(0) { $0 + $1.pageCount }
                statItem(value: "\(totalPages)", label: "Pages")
            }
            .padding(.vertical, 16)
        }
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.botanicalDisplay(22))
                .foregroundStyle(.olive)
            Text(label)
                .font(.botanicalItalic(12))
                .foregroundStyle(.deepBrown.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}
