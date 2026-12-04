import Foundation

/// The stops on the live view's time slider, oldest first. Keep the same number of
/// past and future stops so Now sits in the middle of the slider.
///
/// To add or change a date, edit the cases and the three switches below. The slider,
/// the overlays and VoiceOver all read from this enum, so nothing else needs changing.
///
/// All distances are illustrative (see `SiteData`).
enum Epoch: Int, CaseIterable, Identifiable {
    case y1950, y2000, now, y2050, y2100

    var id: Int { rawValue }

    /// Text shown under the slider stop.
    var label: String {
        switch self {
        case .y1950: "1950"
        case .y2000: "2000"
        case .now: "Now"
        case .y2050: "2050"
        case .y2100: "2100"
        }
    }

    var isPast: Bool { rawValue < Epoch.now.rawValue }
    var isFuture: Bool { rawValue > Epoch.now.rawValue }

    /// Where the cliff edge was, or is likely to be, compared with today's edge.
    /// In scene design units (see `SceneGeometry`): negative is out to sea, positive is inland.
    var edgeShift: CGFloat {
        switch self {
        case .y1950: -36
        case .y2000: -13
        case .now: 0
        case .y2050: 52
        case .y2100: 101
        }
    }

    /// Extra distance, in points, that a future line moves inland under higher emissions.
    var higherEmissionsOffset: CGFloat {
        switch self {
        case .y2050: 14
        case .y2100: 24
        default: 0
        }
    }

    /// How VoiceOver reads this stop.
    var accessibilityName: String {
        self == .now ? "Now" : "Year \(label)"
    }
}
