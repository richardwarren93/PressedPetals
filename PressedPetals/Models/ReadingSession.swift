import Foundation
import SwiftData

@Model
final class ReadingSession {
    var book: Book?
    var date: Date
    var pagesRead: Int
    var durationSeconds: Int?

    var durationFormatted: String? {
        guard let seconds = durationSeconds else { return nil }
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    init(book: Book, pagesRead: Int, durationSeconds: Int? = nil) {
        self.book = book
        self.date = Date()
        self.pagesRead = pagesRead
        self.durationSeconds = durationSeconds
    }
}
