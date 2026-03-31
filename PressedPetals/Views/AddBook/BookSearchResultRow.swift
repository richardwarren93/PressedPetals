import SwiftUI

struct BookSearchResultRow: View {
    let result: GoogleBookResult

    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            if let coverURL = result.coverURL, let url = URL(string: coverURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 48, height: 68)
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    default:
                        thumbnailPlaceholder
                    }
                }
            } else {
                thumbnailPlaceholder
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.botanicalBody(15))
                    .foregroundStyle(.olive)
                    .lineLimit(2)

                Text(result.authors)
                    .font(.botanicalItalic(13))
                    .foregroundStyle(.deepBrown.opacity(0.7))
                    .lineLimit(1)

                if result.pageCount > 0 {
                    Text("\(result.pageCount) pages")
                        .font(.botanicalBody(11))
                        .foregroundStyle(.sage)
                }
            }

            Spacer()

            Image(systemName: "plus.circle")
                .font(.system(size: 22))
                .foregroundStyle(.terracotta)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
    }

    private var thumbnailPlaceholder: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(Color.parchment)
            .frame(width: 48, height: 68)
            .overlay(
                Image(systemName: "book.closed")
                    .font(.system(size: 16))
                    .foregroundStyle(.sage.opacity(0.4))
            )
    }
}
