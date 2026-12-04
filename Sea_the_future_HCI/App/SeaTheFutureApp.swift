import SwiftUI

/// App entry point. All shared state lives in `AppState`, which every screen reads
/// from the environment.
@main
struct SeaTheFutureApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
        }
    }
}
