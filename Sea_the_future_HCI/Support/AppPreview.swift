import SwiftUI

/// Runs the real app inside Xcode's Canvas, already on the screen you choose, so
/// every button and Back works in the preview just as it does on a phone.
///
///     #Preview { AppPreview(path: [.safety, .live]) }
///     #Preview { AppPreview(path: [.safety, .live]) { $0.useCamera = false } }
struct AppPreview: View {
    @StateObject private var app: AppState

    /// - Parameters:
    ///   - path: Screens to open on top of Home, in order (the same order the user taps through).
    ///   - configure: Optional changes to the starting state, such as showing the edge warning.
    init(path: [Screen] = [], configure: (AppState) -> Void = { _ in }) {
        let state = AppState()
        state.path = path
        configure(state)
        _app = StateObject(wrappedValue: state)
    }

    var body: some View {
        RootView()
            .environmentObject(app)
    }
}
