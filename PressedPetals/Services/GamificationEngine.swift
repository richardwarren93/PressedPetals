import Foundation
import SwiftData

/// Checks reading milestones and unlocks flowers.
@Observable
final class GamificationEngine {
    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// Call after every reading session or status change to check for new unlocks.
    func checkAllTriggers() -> [Flower] {
        let flowers = fetchFlowers()
        let books = fetchBooks()
        let sessions = fetchSessions()
        var newlyUnlocked: [Flower] = []

        let finishedCount = books.filter(\.isFinished).count
        let totalPages = sessions.reduce(0) { $0 + $1.pagesRead }
        let streak = StreakTracker.currentStreak(from: sessions)

        for flower in flowers where !flower.isUnlocked {
            let shouldUnlock: Bool = {
                switch flower.trigger {
                case .firstSession:
                    return !sessions.isEmpty
                case .finishBooks1:
                    return finishedCount >= 1
                case .finishBooks3:
                    return finishedCount >= 3
                case .finishBooks5:
                    return finishedCount >= 5
                case .finishBooks10:
                    return finishedCount >= 10
                case .finishBooks25:
                    return finishedCount >= 25
                case .streak7:
                    return streak >= 7
                case .streak14:
                    return streak >= 14
                case .streak30:
                    return streak >= 30
                case .streak60:
                    return streak >= 60
                case .streak100:
                    return streak >= 100
                case .pages500:
                    return totalPages >= 500
                case .pages1000:
                    return totalPages >= 1000
                case .pages5000:
                    return totalPages >= 5000
                case .finishInOneDay:
                    return checkFinishedInOneDay(books)
                case .nightOwl:
                    return checkNightOwl(sessions)
                case .earlyBird:
                    return checkEarlyBird(sessions)
                case .bookworm:
                    return checkBookworm(sessions)
                case .genreDiversity5:
                    // Simplified: check if 5+ different authors
                    let uniqueAuthors = Set(books.filter(\.isFinished).map(\.author))
                    return uniqueAuthors.count >= 5
                case .weeklyChallenge, .monthlyChallenge:
                    // These are unlocked directly by the challenge system
                    return false
                }
            }()

            if shouldUnlock {
                flower.isUnlocked = true
                flower.dateUnlocked = Date()
                newlyUnlocked.append(flower)
            }
        }

        // Check garden level
        updateGarden(finishedBooks: finishedCount)

        return newlyUnlocked
    }

    /// Unlock a specific flower by trigger (used by challenge system).
    func unlockFlower(trigger: FlowerTrigger) -> Flower? {
        let flowers = fetchFlowers()
        guard let flower = flowers.first(where: { $0.trigger == trigger && !$0.isUnlocked }) else { return nil }
        flower.isUnlocked = true
        flower.dateUnlocked = Date()
        return flower
    }

    // MARK: - Private Checks

    private func checkFinishedInOneDay(_ books: [Book]) -> Bool {
        let calendar = Calendar.current
        return books.contains { book in
            guard let started = book.dateStarted, let finished = book.dateFinished else { return false }
            return calendar.isDate(started, inSameDayAs: finished)
        }
    }

    private func checkNightOwl(_ sessions: [ReadingSession]) -> Bool {
        let calendar = Calendar.current
        return sessions.contains { session in
            let hour = calendar.component(.hour, from: session.date)
            return hour >= 0 && hour < 4
        }
    }

    private func checkEarlyBird(_ sessions: [ReadingSession]) -> Bool {
        let calendar = Calendar.current
        return sessions.contains { session in
            let hour = calendar.component(.hour, from: session.date)
            return hour >= 4 && hour < 6
        }
    }

    private func checkBookworm(_ sessions: [ReadingSession]) -> Bool {
        sessions.contains { session in
            guard let seconds = session.durationSeconds else { return false }
            return seconds >= 3 * 3600 // 3 hours
        }
    }

    private func updateGarden(finishedBooks: Int) {
        let descriptor = FetchDescriptor<Garden>()
        guard let garden = try? modelContext.fetch(descriptor).first else { return }
        garden.totalBooksFinished = finishedBooks
        garden.checkLevelUp()

        // Unlock decorations at milestones
        if finishedBooks >= 5 { garden.hasUnlockedBench = true }
        if finishedBooks >= 10 { garden.hasUnlockedFountain = true }
        if finishedBooks >= 20 { garden.hasUnlockedTrellis = true }
        if finishedBooks >= 35 { garden.hasUnlockedGazebo = true }
    }

    // MARK: - Fetch Helpers

    private func fetchFlowers() -> [Flower] {
        let descriptor = FetchDescriptor<Flower>()
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchBooks() -> [Book] {
        let descriptor = FetchDescriptor<Book>()
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchSessions() -> [ReadingSession] {
        let descriptor = FetchDescriptor<ReadingSession>()
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}
