import SwiftUI

/// Colours and fonts. Use these instead of writing colours inline.
enum Theme {
    // Deep sea navy, clear teal, foam and sand, with one warm accent for risk.
    static let ink = Color(red: 0.04, green: 0.17, blue: 0.24)
    static let mid = Color(red: 0.29, green: 0.38, blue: 0.43)
    static let teal = Color(red: 0.05, green: 0.49, blue: 0.53)
    static let seafoam = Color(red: 0.75, green: 0.91, blue: 0.89)
    static let foam = Color(red: 0.94, green: 0.97, blue: 0.97)
    static let sand = Color(red: 0.96, green: 0.94, blue: 0.90)
    static let coral = Color(red: 0.78, green: 0.27, blue: 0.16)

    /// Set this to a font added to the project, for example "Outfit-SemiBold", to
    /// restyle every title. nil uses the system rounded font.
    static let displayFontName: String? = nil

    /// Font for screen titles and big numbers.
    static func display(_ size: CGFloat) -> Font {
        if let displayFontName {
            return .custom(displayFontName, size: size)
        }
        return .system(size: size, weight: .bold, design: .rounded)
    }
}
