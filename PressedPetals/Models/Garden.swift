import Foundation
import SwiftData

enum GardenLevel: Int, Codable, CaseIterable {
    case windowsill = 0
    case balcony = 1
    case gardenBed = 2
    case meadow = 3
    case botanicalGarden = 4

    var name: String {
        switch self {
        case .windowsill: "Windowsill"
        case .balcony: "Balcony"
        case .gardenBed: "Garden Bed"
        case .meadow: "Meadow"
        case .botanicalGarden: "Botanical Garden"
        }
    }

    var booksRequired: Int {
        switch self {
        case .windowsill: 0
        case .balcony: 3
        case .gardenBed: 8
        case .meadow: 15
        case .botanicalGarden: 30
        }
    }

    var maxFlowerSlots: Int {
        switch self {
        case .windowsill: 3
        case .balcony: 6
        case .gardenBed: 12
        case .meadow: 20
        case .botanicalGarden: 40
        }
    }

    var description: String {
        switch self {
        case .windowsill: "A sunny windowsill with room for a few pots"
        case .balcony: "A cozy balcony with planters and hanging baskets"
        case .gardenBed: "A proper garden bed with rich soil"
        case .meadow: "A sprawling meadow full of wildflowers"
        case .botanicalGarden: "A magnificent botanical garden"
        }
    }

    /// Next level, if any.
    var next: GardenLevel? {
        GardenLevel(rawValue: rawValue + 1)
    }
}

@Model
final class Garden {
    var levelRaw: Int
    var totalBooksFinished: Int
    var hasUnlockedBench: Bool
    var hasUnlockedFountain: Bool
    var hasUnlockedTrellis: Bool
    var hasUnlockedGazebo: Bool

    var level: GardenLevel {
        get { GardenLevel(rawValue: levelRaw) ?? .windowsill }
        set { levelRaw = newValue.rawValue }
    }

    var progressToNextLevel: Double {
        guard let next = level.next else { return 1.0 }
        let current = level.booksRequired
        let needed = next.booksRequired - current
        let progress = totalBooksFinished - current
        return min(1.0, Double(progress) / Double(needed))
    }

    init() {
        self.levelRaw = GardenLevel.windowsill.rawValue
        self.totalBooksFinished = 0
        self.hasUnlockedBench = false
        self.hasUnlockedFountain = false
        self.hasUnlockedTrellis = false
        self.hasUnlockedGazebo = false
    }

    func checkLevelUp() {
        for gardenLevel in GardenLevel.allCases.reversed() {
            if totalBooksFinished >= gardenLevel.booksRequired {
                if gardenLevel.rawValue > levelRaw {
                    level = gardenLevel
                }
                break
            }
        }
    }
}
