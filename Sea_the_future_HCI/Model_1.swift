import SwiftUI
import UIKit
import Combine

// MARK: - Navigation

/// One case per screen after Home (S1). Numbers match the paper prototype.
enum Screen: Hashable {
    case safety          // S2
    case live            // S3
    case explain         // S4
    case addPhoto        // S5
    case howSure         // S6
    case contribution    // S7
    case howItWorks      // S9
    case settings        // S10
    case myContributions // S11
}

// MARK: - Enums used by the controls

enum Epoch: Int, CaseIterable, Identifiable {
    case past, now, y2050, y2100
    var id: Int { rawValue }
    var label: String {
        switch self {
        case .past: return "Past"
        case .now: return "Now"
        case .y2050: return "2050"
        case .y2100: return "2100"
        }
    }
}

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

struct Contribution: Identifiable {
    let id = UUID()
    let date: String
    let site: String
    let tide: Tide
    let waves: Waves
    let note: String
    var used: Bool
}

// MARK: - Prototype data
// These numbers are ILLUSTRATIVE so the prototype feels finished. They are not real
// projections for a real place. Say so in your report, and swap in cited figures
// (for example a published emissions scenario) if you ever build this for real.

enum SiteData {
    static let appName = "Sea the Future"
    static let tagline = "Watch how the coast change."
    static let site = "Hallow Point"
    static let edgeDistance = "9"
    static let warnDistance = "4"
    static let seaRise = "24"
    static let earlierYear = "2019"
    static let source = "Prototype data, for illustration only."
    static let usedSentence = "Photos from the same spot show how fast the edge is moving, and help scientists check their models."
    static let photosAtSite = "128"
    static let photosUsed = "41"

    /// Likely retreat by 2050, in metres: (from, to).
    static func range(_ e: Emissions) -> (a: String, b: String) {
        e == .lower ? ("6", "11") : ("8", "14")
    }
}

// MARK: - App state (the Model plus the little bit of controller logic)

final class AppState: ObservableObject {
    @Published var path: [Screen] = []

    // S3 controls
    @Published var epoch: Epoch = .now
    @Published var emissions: Emissions = .lower
    @Published var showEdgeWarning = false
    @Published var overlayShift: CGFloat = 0   // lets you line the lines up with a real horizon

    // S10 settings
    @Published var useMetres = true
    @Published var textSizeIndex = 1
    @Published var vibrate = true
    @Published var blurFaces = true
    @Published var useCamera = false

    // S5/S7/S11
    @Published var contributions: [Contribution] = [
        Contribution(date: "12 Oct", site: SiteData.site, tide: .low, waves: .calm, note: "", used: true),
        Contribution(date: "3 Nov", site: SiteData.site, tide: .mid, waves: .rough, note: "", used: false)
    ]

    var unit: String { useMetres ? "m" : "ft" }

    var dynamicSize: DynamicTypeSize {
        switch textSizeIndex {
        case 0: return .medium
        case 2: return .xxLarge
        default: return .large
        }
    }

    /// Pop back to the live AR screen (S3).
    func goToLive() {
        if let i = path.lastIndex(of: .live) {
            path = Array(path.prefix(through: i))
        }
    }

    /// Called by "Send to scientists" on S5. Replaces S5 with S7 so Back returns to S3.
    func submit(tide: Tide, waves: Waves, note: String) {
        contributions.insert(
            Contribution(date: "Today", site: SiteData.site, tide: tide, waves: waves, note: note, used: false),
            at: 0
        )
        if path.last == .addPhoto { path.removeLast() }
        path.append(.contribution)
    }
}

// MARK: - Look

enum Theme {
    // Deep sea navy, clear teal, foam and sand, with one warm accent for risk.
    static let ink = Color(red: 0.04, green: 0.17, blue: 0.24)
    static let mid = Color(red: 0.29, green: 0.38, blue: 0.43)
    static let teal = Color(red: 0.05, green: 0.49, blue: 0.53)
    static let seafoam = Color(red: 0.75, green: 0.91, blue: 0.89)
    static let foam = Color(red: 0.94, green: 0.97, blue: 0.97)
    static let sand = Color(red: 0.96, green: 0.94, blue: 0.90)
    static let coral = Color(red: 0.78, green: 0.27, blue: 0.16)

    /// Set this to a font you add to the project, for example "Outfit-SemiBold" or
    /// "PlusJakartaSans-Bold", to restyle every title. nil uses system rounded.
    static let displayFontName: String? = nil

    static func display(_ size: CGFloat) -> Font {
        if let name = displayFontName { return .custom(name, size: size) }
        return .system(size: size, weight: .bold, design: .rounded)
    }
}

enum Haptics {
    static func tick() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func warn() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
