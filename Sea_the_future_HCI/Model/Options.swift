import SwiftUI

// Small choice types used by pickers across the app.

enum Emissions: String, CaseIterable, Identifiable {
    case lower = "Lower"
    case higher = "Higher"

    var id: String { rawValue }
}

enum Tide: String, CaseIterable, Identifiable {
    case low = "Low"
    case mid = "Mid"
    case high = "High"
    case unsure = "Not sure"

    var id: String { rawValue }
}

enum Waves: String, CaseIterable, Identifiable {
    case calm = "Calm"
    case moderate = "Moderate"
    case rough = "Rough"

    var id: String { rawValue }
}

enum DistanceUnit: String, CaseIterable, Identifiable {
    case metres = "Metres"
    case feet = "Feet"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .metres: "m"
        case .feet: "ft"
        }
    }
}

enum TextSize: Int, CaseIterable, Identifiable {
    case small, medium, large

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        }
    }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: .medium
        case .medium: .large
        case .large: .xxLarge
        }
    }
}
