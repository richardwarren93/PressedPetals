import Foundation
import SwiftData

enum ReadingStatus: String, Codable, CaseIterable {
    case wantToRead = "Want to Read"
    case reading = "Reading"
    case finished = "Finished"

    var icon: String {
        switch self {
        case .wantToRead: "bookmark"
        case .reading: "book.fill"
        case .finished: "checkmark.seal.fill"
        }
    }
}

@Model
final class Book {
    var title: String
    var author: String
    var coverURL: String?
    var isbn: String?
    var pageCount: Int
    var currentPage: Int
    var statusRaw: String
    var dateAdded: Date
    var dateStarted: Date?
    var dateFinished: Date?
    var bookDescription: String?
    var gardenX: Double?
    var gardenY: Double?

    @Relationship(deleteRule: .cascade, inverse: \ReadingSession.book)
    var readingSessions: [ReadingSession] = []

    @Relationship(inverse: \Flower.earnedFromBook)
    var flowerReward: Flower?

    var status: ReadingStatus {
        get { ReadingStatus(rawValue: statusRaw) ?? .wantToRead }
        set { statusRaw = newValue.rawValue }
    }

    var progress: Double {
        guard pageCount > 0 else { return 0 }
        return Double(currentPage) / Double(pageCount)
    }

    var isFinished: Bool { status == .finished }

    init(
        title: String,
        author: String,
        coverURL: String? = nil,
        isbn: String? = nil,
        pageCount: Int = 0,
        bookDescription: String? = nil
    ) {
        self.title = title
        self.author = author
        self.coverURL = coverURL
        self.isbn = isbn
        self.pageCount = pageCount
        self.currentPage = 0
        self.statusRaw = ReadingStatus.wantToRead.rawValue
        self.dateAdded = Date()
        self.bookDescription = bookDescription
    }
}
