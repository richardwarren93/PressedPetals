import Foundation

enum StreakTracker {
    /// Calculate the current reading streak from a list of sessions.
    static func currentStreak(from sessions: [ReadingSession]) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // Get unique reading days, sorted descending
        let readingDays = Set(sessions.map { calendar.startOfDay(for: $0.date) })
            .sorted(by: >)

        guard !readingDays.isEmpty else { return 0 }

        // Check if most recent reading day is today or yesterday
        let mostRecent = readingDays[0]
        let daysSinceLast = calendar.dateComponents([.day], from: mostRecent, to: today).day ?? 0

        guard daysSinceLast <= 1 else { return 0 }

        // Count consecutive days backward
        var streak = 1
        var previousDay = mostRecent

        for day in readingDays.dropFirst() {
            let diff = calendar.dateComponents([.day], from: day, to: previousDay).day ?? 0
            if diff == 1 {
                streak += 1
                previousDay = day
            } else if diff > 1 {
                break
            }
            // diff == 0 means same day, skip
        }

        return streak
    }

    /// Check if the user used their weekly streak freeze.
    static func canUseStreakFreeze() -> Bool {
        let lastFreezeKey = "lastStreakFreezeDate"
        let calendar = Calendar.current

        if let lastFreeze = UserDefaults.standard.object(forKey: lastFreezeKey) as? Date {
            let weekOfLastFreeze = calendar.component(.weekOfYear, from: lastFreeze)
            let currentWeek = calendar.component(.weekOfYear, from: Date())
            return weekOfLastFreeze != currentWeek
        }
        return true
    }

    static func useStreakFreeze() {
        UserDefaults.standard.set(Date(), forKey: "lastStreakFreezeDate")
    }
}
