import UIKit

/// Vibrations. Callers check `AppState.vibrate` before using these.
enum Haptics {
    /// A light tap, for moving between slider stops.
    static func tick() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// A warning buzz, for the edge warning.
    static func warn() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
