import SwiftUI

/// A book displayed as a pressed-flower botanical bookmark card.
struct BookCardView: View {
    let book: Book

    // Each book gets a deterministic "flower accent" based on its title hash
    private var accentFlower: String {
        let flowers = ["leaf.fill", "camera.macro", "sparkle", "star.fill", "heart.fill"]
        let index = abs(book.title.hashValue) % flowers.count
        return flowers[index]
    }

    private var accentColor: Color {
        switch book.status {
        case .wantToRead: .fadedGold
        case .reading: .sage
        case .finished: .terracotta
        }
    }

    var body: some View {
        PaperCard {
            VStack(alignment: .leading, spacing: 8) {
                // Book cover or placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.parchment)
                        .frame(height: 160)

                    if let coverURL = book.coverURL, let url = URL(string: coverURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 160)
                                    .clipped()
                            case .failure:
                                coverPlaceholder
                            case .empty:
                                ProgressView()
                                    .tint(.sage)
                            @unknown default:
                                coverPlaceholder
                            }
                        }
                    } else {
                        coverPlaceholder
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 4))

                // Small flower accent
                HStack {
                    Image(systemName: accentFlower)
                        .font(.system(size: 10))
                        .foregroundStyle(accentColor)

                    if book.status == .reading {
                        // Mini progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.parchment)
                                    .frame(height: 3)
                                Capsule()
                                    .fill(Color.sage)
                                    .frame(width: geo.size.width * book.progress, height: 3)
                            }
                        }
                        .frame(height: 3)
                    }

                    Spacer()

                    if book.isFinished {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.sage)
                    }
                }

                // Title
                Text(book.title)
                    .font(.botanicalBody(13))
                    .foregroundStyle(.olive)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                // Author
                Text(book.author)
                    .font(.botanicalItalic(11))
                    .foregroundStyle(.deepBrown.opacity(0.7))
                    .lineLimit(1)
            }
            .padding(10)
        }
    }

    private var coverPlaceholder: some View {
        VStack(spacing: 8) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 32))
                .foregroundStyle(.sage.opacity(0.4))
            Text(book.title)
                .font(.botanicalItalic(10))
                .foregroundStyle(.olive.opacity(0.5))
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .frame(height: 160)
    }
}
