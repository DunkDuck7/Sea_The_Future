import SwiftUI
import UIKit
import Combine

/// The single source of truth for the prototype: where the user is in the flow,
/// the live view controls, the settings and the photos they have sent.
final class AppState: ObservableObject {

    // MARK: Navigation

    /// Screens pushed on top of Home. Append to go forward, remove to go back.
    @Published var path: [Screen] = []

    // MARK: Live AR view (S3)

    @Published var epoch: Epoch = .now
    @Published var emissions: Emissions = .lower
    /// Shows the S8 "Step back" warning over the live view.
    @Published var showEdgeWarning = false
    /// Manual alignment of the overlay with the real camera image (prototype-only real
    /// camera mode). Ignored when the drawn scene is showing.
    @Published var overlayOffset: CGSize = .zero
    @Published var overlayScale: CGFloat = 1
    @Published var overlayRotation: Double = 0

    var isOverlayAligned: Bool {
        overlayOffset != .zero || overlayScale != 1 || overlayRotation != 0
    }

    func resetOverlayAlignment() {
        overlayOffset = .zero
        overlayScale = 1
        overlayRotation = 0
    }

    // MARK: Settings (S10)

    @Published var units: DistanceUnit = .metres
    @Published var textSize: TextSize = .medium
    /// Off by default: the low-fi participant did not want vibrations near the edge.
    @Published var vibrate = false
    @Published var blurFaces = true
    @Published var useCamera = false

    // MARK: Contributions (S5, S7, S11)

    @Published var contributions: [Contribution] = Contribution.samples

    var usedContributionCount: Int {
        contributions.filter(\.used).count
    }

    // MARK: Actions

    /// Goes back to the live AR view (S3), leaving it on screen.
    func returnToLiveView() {
        guard let index = path.lastIndex(of: .live) else { return }
        path = Array(path.prefix(through: index))
    }

    /// "Send to scientists" on S5. Replaces S5 with S7, so Back returns to the live view.
    func submitPhoto(tide: Tide, waves: Waves, note: String, photo: UIImage?) {
        let contribution = Contribution(
            date: "Today",
            site: SiteData.site,
            tide: tide,
            waves: waves,
            note: note,
            used: false,
            photo: photo
        )
        contributions.insert(contribution, at: 0)
        if path.last == .addPhoto { path.removeLast() }
        path.append(.contribution)
    }
}
