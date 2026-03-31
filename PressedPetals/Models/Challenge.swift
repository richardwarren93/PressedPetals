import Foundation
import SwiftData

enum ChallengeType: String, Codable {
    case weekly
    case monthly
}

@Model
final class Challenge {
    var title: String
    var challengeDescription: String
    var typeRaw: String
    var targetValue: Int
    var currentValue: Int
    var startDate: Date
    var endDate: Date
    var isCompleted: Bool
    var flowerRewardName: String?

    var type: ChallengeType {
        get { ChallengeType(rawValue: typeRaw) ?? .weekly }
        set { typeRaw = newValue.rawValue }
    }

    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(1.0, Double(currentValue) / Double(targetValue))
    }

    var isExpired: Bool {
        Date() > endDate
    }

    var isActive: Bool {
        !isCompleted && !isExpired
    }

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: endDate).day ?? 0
    }

    init(
        title: String,
        description: String,
        type: ChallengeType,
        targetValue: Int,
        startDate: Date,
        endDate: Date,
        flowerRewardName: String? = nil
    ) {
        self.title = title
        self.challengeDescription = description
        self.typeRaw = type.rawValue
        self.targetValue = targetValue
        self.currentValue = 0
        self.startDate = startDate
        self.endDate = endDate
        self.isCompleted = false
        self.flowerRewardName = flowerRewardName
    }
}

/// Generates weekly and monthly challenges.
enum ChallengeGenerator {
    static func weeklyChallenge(startingFrom date: Date = Date()) -> Challenge {
        let calendar = Calendar.current
        let endDate = calendar.date(byAdding: .day, value: 7, to: date)!

        let templates: [(String, String, Int)] = [
            ("Page Turner", "Read 100 pages this week", 100),
            ("Daily Reader", "Read every day this week", 7),
            ("Chapter Crusher", "Finish 5 chapters this week", 5),
            ("Session Pro", "Log 5 reading sessions", 5),
        ]

        let template = templates.randomElement()!
        return Challenge(
            title: template.0,
            description: template.1,
            type: .weekly,
            targetValue: template.2,
            startDate: date,
            endDate: endDate,
            flowerRewardName: "Iris"
        )
    }

    static func monthlyChallenge(startingFrom date: Date = Date()) -> Challenge {
        let calendar = Calendar.current
        let endDate = calendar.date(byAdding: .month, value: 1, to: date)!

        let templates: [(String, String, Int)] = [
            ("Book Binge", "Finish 2 books this month", 2),
            ("Marathon Reader", "Read 500 pages this month", 500),
            ("Consistent Reader", "Read 20 days this month", 20),
            ("Explorer", "Start 3 new books this month", 3),
        ]

        let template = templates.randomElement()!
        return Challenge(
            title: template.0,
            description: template.1,
            type: .monthly,
            targetValue: template.2,
            startDate: date,
            endDate: endDate,
            flowerRewardName: "Lotus"
        )
    }
}
