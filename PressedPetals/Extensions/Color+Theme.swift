import SwiftUI

extension Color {
    // MARK: - Pressed Petals Theme

    /// Warm parchment background — #F5E6D0
    static let parchment = Color(red: 0.961, green: 0.902, blue: 0.816)

    /// Cream surface — #FDF8F0
    static let cream = Color(red: 0.992, green: 0.973, blue: 0.941)

    /// Dark olive primary text — #3D3B2F
    static let olive = Color(red: 0.239, green: 0.231, blue: 0.184)

    /// Muted sage accent — #8B9A6B
    static let sage = Color(red: 0.545, green: 0.604, blue: 0.420)

    /// Terracotta warm accent — #C4775A
    static let terracotta = Color(red: 0.769, green: 0.467, blue: 0.353)

    /// Faded gold for locked items — #D4C5A0
    static let fadedGold = Color(red: 0.831, green: 0.773, blue: 0.627)

    /// Deep brown for borders — #6B5B4A
    static let deepBrown = Color(red: 0.420, green: 0.357, blue: 0.290)
}

extension Font {
    // MARK: - Pressed Petals Typography

    /// Script/display font for headings
    static func botanicalDisplay(_ size: CGFloat) -> Font {
        .custom("Georgia-BoldItalic", size: size)
    }

    /// Serif body font
    static func botanicalBody(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }

    /// Italic serif for Latin names and accents
    static func botanicalItalic(_ size: CGFloat) -> Font {
        .custom("Georgia-Italic", size: size)
    }
}

extension ShapeStyle where Self == Color {
    static var parchment: Color { .parchment }
    static var cream: Color { .cream }
    static var olive: Color { .olive }
    static var sage: Color { .sage }
    static var terracotta: Color { .terracotta }
}
