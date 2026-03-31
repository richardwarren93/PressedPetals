import Foundation
import SwiftData

enum FlowerRarity: String, Codable, CaseIterable {
    case common
    case uncommon
    case rare
    case epic
    case legendary

    var label: String { rawValue.capitalized }

    var color: String {
        switch self {
        case .common: "sage"
        case .uncommon: "olive"
        case .rare: "terracotta"
        case .epic: "deepBrown"
        case .legendary: "fadedGold"
        }
    }
}

enum FlowerTrigger: String, Codable {
    case finishBooks1
    case finishBooks3
    case finishBooks5
    case finishBooks10
    case finishBooks25
    case streak7
    case streak14
    case streak30
    case streak60
    case streak100
    case pages500
    case pages1000
    case pages5000
    case finishInOneDay
    case firstSession
    case monthlyChallenge
    case weeklyChallenge
    case genreDiversity5
    case nightOwl         // Read after midnight
    case earlyBird        // Read before 6am
    case bookworm         // 3+ hours in one session
}

@Model
final class Flower {
    var name: String
    var latinName: String
    var imageName: String
    var rarityRaw: String
    var triggerRaw: String
    var unlockDescription: String
    var isUnlocked: Bool
    var dateUnlocked: Date?
    var earnedFromBook: Book?

    var rarity: FlowerRarity {
        get { FlowerRarity(rawValue: rarityRaw) ?? .common }
        set { rarityRaw = newValue.rawValue }
    }

    var trigger: FlowerTrigger {
        get { FlowerTrigger(rawValue: triggerRaw) ?? .firstSession }
        set { triggerRaw = newValue.rawValue }
    }

    init(
        name: String,
        latinName: String,
        imageName: String,
        rarity: FlowerRarity,
        trigger: FlowerTrigger,
        unlockDescription: String
    ) {
        self.name = name
        self.latinName = latinName
        self.imageName = imageName
        self.rarityRaw = rarity.rawValue
        self.triggerRaw = trigger.rawValue
        self.unlockDescription = unlockDescription
        self.isUnlocked = false
    }
}

/// Default flower catalog — seeded on first launch.
enum FlowerCatalog {
    static let all: [(name: String, latin: String, image: String, rarity: FlowerRarity, trigger: FlowerTrigger, desc: String)] = [
        ("Daisy", "Bellis perennis", "flower_daisy", .common, .finishBooks1, "Finish your first book"),
        ("Clover", "Trifolium repens", "flower_clover", .common, .firstSession, "Log your first reading session"),
        ("Buttercup", "Ranunculus acris", "flower_buttercup", .common, .finishBooks3, "Finish 3 books"),
        ("Lavender", "Lavandula angustifolia", "flower_lavender", .uncommon, .finishBooks5, "Finish 5 books"),
        ("Violet", "Viola odorata", "flower_violet", .uncommon, .pages500, "Read 500 pages total"),
        ("Poppy", "Papaver rhoeas", "flower_poppy", .uncommon, .streak7, "Maintain a 7-day reading streak"),
        ("Morning Glory", "Ipomoea purpurea", "flower_morning_glory", .rare, .streak14, "Maintain a 14-day streak"),
        ("Rose", "Rosa gallica", "flower_rose", .rare, .finishBooks10, "Finish 10 books"),
        ("Sunflower", "Helianthus annuus", "flower_sunflower", .rare, .pages1000, "Read 1,000 pages total"),
        ("Forget-Me-Not", "Myosotis sylvatica", "flower_forget_me_not", .rare, .finishInOneDay, "Finish a book in a single day"),
        ("Iris", "Iris germanica", "flower_iris", .rare, .weeklyChallenge, "Complete a weekly challenge"),
        ("Peony", "Paeonia lactiflora", "flower_peony", .epic, .streak30, "Maintain a 30-day streak"),
        ("Orchid", "Orchidaceae", "flower_orchid", .epic, .streak60, "Maintain a 60-day streak"),
        ("Hibiscus", "Hibiscus rosa-sinensis", "flower_hibiscus", .epic, .finishBooks25, "Finish 25 books"),
        ("Magnolia", "Magnolia grandiflora", "flower_magnolia", .epic, .pages5000, "Read 5,000 pages total"),
        ("Lotus", "Nelumbo nucifera", "flower_lotus", .epic, .monthlyChallenge, "Complete a monthly challenge"),
        ("Night Jasmine", "Cestrum nocturnum", "flower_jasmine", .rare, .nightOwl, "Read past midnight"),
        ("Cherry Blossom", "Prunus serrulata", "flower_cherry_blossom", .legendary, .streak100, "Maintain a 100-day streak"),
        ("Edelweiss", "Leontopodium nivale", "flower_edelweiss", .legendary, .genreDiversity5, "Read books from 5 different genres"),
        ("Passion Flower", "Passiflora incarnata", "flower_passion_flower", .epic, .bookworm, "Read 3+ hours in one session"),
    ]

    static func seedFlowers() -> [Flower] {
        all.map { item in
            Flower(
                name: item.name,
                latinName: item.latin,
                imageName: item.image,
                rarity: item.rarity,
                trigger: item.trigger,
                unlockDescription: item.desc
            )
        }
    }
}
