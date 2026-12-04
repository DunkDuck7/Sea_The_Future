import Foundation
import UIKit

/// A photo the user has sent to scientists from S5.
struct Contribution: Identifiable {
    let id = UUID()
    let date: String
    let site: String
    let tide: Tide
    let waves: Waves
    let note: String
    var used: Bool
    /// The photo taken with the real camera. nil for the samples, and when the camera is off.
    var photo: UIImage? = nil
}

extension Contribution {
    /// Two earlier photos, so S7 and S11 never look empty in the prototype.
    static let samples: [Contribution] = [
        Contribution(date: "12 Oct", site: SiteData.site, tide: .low, waves: .calm, note: "", used: true),
        Contribution(date: "3 Nov", site: SiteData.site, tide: .mid, waves: .rough, note: "", used: false)
    ]
}
