import Foundation

// These numbers are ILLUSTRATIVE so the prototype feels finished. They are not real
// projections for a real place. Say so in the report, and swap in cited figures
// (for example a published emissions scenario) if this is ever built for real.
// The timeline's edge positions live in `Epoch.edgeShift`.

/// Fixed text and figures for the one demo site.
enum SiteData {
    static let appName = "Sea the Future"
    static let tagline = "Watch how the coast changes."
    static let purpose = "See how this coast is changing, and send photos to help scientists track it."
    static let site = "Hallow Point"

    static let edgeDistance = "9"
    static let warnDistance = "4"
    static let earlierPhotoYear = "2019"

    static let photosAtSite = "128"
    static let photosUsed = "41"

    static let source = "Prototype data, for illustration only."
    static let howPhotosAreUsed = "Photos from the same spot show how fast the edge is moving, and help scientists check their models."

    /// Likely retreat of the edge by 2050 or 2100, in the user's chosen unit.
    /// Past stops and Now fall back to 2050, the year How sure? opens on.
    static func likelyRetreat(by epoch: Epoch, _ emissions: Emissions) -> RetreatRange {
        switch (epoch == .y2100, emissions) {
        case (false, .lower): RetreatRange(year: "2050", low: "6", high: "11", rulerStart: 0.28, rulerEnd: 0.60)
        case (false, .higher): RetreatRange(year: "2050", low: "8", high: "14", rulerStart: 0.42, rulerEnd: 0.84)
        case (true, .lower): RetreatRange(year: "2100", low: "12", high: "20", rulerStart: 0.45, rulerEnd: 0.75)
        case (true, .higher): RetreatRange(year: "2100", low: "16", high: "27", rulerStart: 0.55, rulerEnd: 0.88)
        }
    }

    /// How much higher the sea is likely to be than today, in centimetres.
    static func seaRiseCentimetres(by epoch: Epoch) -> String {
        epoch == .y2100 ? "60" : "24"
    }
}

struct RetreatRange {
    let year: String
    let low: String
    let high: String
    /// Where the range sits on the How sure? ruler, as fractions of its width.
    let rulerStart: CGFloat
    let rulerEnd: CGFloat
}
