import Foundation

// These numbers are ILLUSTRATIVE so the prototype feels finished. They are not real
// projections for a real place. Say so in the report, and swap in cited figures
// (for example a published emissions scenario) if this is ever built for real.
// The timeline's edge positions live in `Epoch.edgeShift`.

/// Fixed text and figures for the one demo site.
enum SiteData {
    static let appName = "Sea the Future"
    static let tagline = "Watch how the coast changes."
    static let site = "Hallow Point"

    static let edgeDistance = "9"
    static let warnDistance = "4"
    static let seaRiseCentimetres = "24"
    static let earlierPhotoYear = "2019"

    static let photosAtSite = "128"
    static let photosUsed = "41"

    static let source = "Prototype data, for illustration only."
    static let howPhotosAreUsed = "Photos from the same spot show how fast the edge is moving, and help scientists check their models."

    /// Likely retreat of the edge by 2050, in the user's chosen unit.
    static func likelyRetreatBy2050(_ emissions: Emissions) -> RetreatRange {
        switch emissions {
        case .lower: RetreatRange(low: "6", high: "11")
        case .higher: RetreatRange(low: "8", high: "14")
        }
    }
}

struct RetreatRange {
    let low: String
    let high: String
}
