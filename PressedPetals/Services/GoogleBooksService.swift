import Foundation

/// Result from Google Books API search.
struct GoogleBookResult: Identifiable {
    let id: String
    let title: String
    let authors: String
    let coverURL: String?
    let pageCount: Int
    let isbn: String?
    let description: String?
}

actor GoogleBooksService {
    static let shared = GoogleBooksService()
    private let baseURL = "https://www.googleapis.com/books/v1/volumes"

    func search(query: String) async throws -> [GoogleBookResult] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }

        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "\(baseURL)?q=\(encoded)&maxResults=20&printType=books") else {
            throw GoogleBooksError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw GoogleBooksError.requestFailed
        }

        let json = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        return (json.items ?? []).compactMap { item in
            let info = item.volumeInfo
            let isbn = info.industryIdentifiers?.first(where: { $0.type == "ISBN_13" })?.identifier
                ?? info.industryIdentifiers?.first?.identifier

            // Prefer HTTPS thumbnail
            var coverURL = info.imageLinks?.thumbnail ?? info.imageLinks?.smallThumbnail
            coverURL = coverURL?.replacingOccurrences(of: "http://", with: "https://")

            return GoogleBookResult(
                id: item.id,
                title: info.title,
                authors: info.authors?.joined(separator: ", ") ?? "Unknown Author",
                coverURL: coverURL,
                pageCount: info.pageCount ?? 0,
                isbn: isbn,
                description: info.description
            )
        }
    }
}

enum GoogleBooksError: LocalizedError {
    case invalidURL
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: "Invalid search query"
        case .requestFailed: "Could not reach Google Books. Check your connection."
        }
    }
}

// MARK: - API Response Models

private struct GoogleBooksResponse: Decodable {
    let items: [GoogleBooksItem]?
}

private struct GoogleBooksItem: Decodable {
    let id: String
    let volumeInfo: VolumeInfo
}

private struct VolumeInfo: Decodable {
    let title: String
    let authors: [String]?
    let description: String?
    let pageCount: Int?
    let imageLinks: ImageLinks?
    let industryIdentifiers: [IndustryIdentifier]?
}

private struct ImageLinks: Decodable {
    let smallThumbnail: String?
    let thumbnail: String?
}

private struct IndustryIdentifier: Decodable {
    let type: String
    let identifier: String
}
