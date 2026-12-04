import SwiftUI

@main
struct CoastalARApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(app)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack(path: $app.path) {
            HomeView()
                .navigationDestination(for: Screen.self) { screen in
                    destination(screen)
                }
        }
        .fontDesign(.rounded)
        .dynamicTypeSize(app.dynamicSize)
        .tint(Theme.ink)
    }

    @ViewBuilder
    private func destination(_ screen: Screen) -> some View {
        switch screen {
        case .safety: SafetyView()
        case .live: LiveARView()
        case .explain: ExplainView()
        case .addPhoto: AddPhotoView()
        case .howSure: HowSureView()
        case .contribution: ContributionView()
        case .howItWorks: HowItWorksView()
        case .settings: SettingsView()
        case .myContributions: MyContributionsView()
        }
    }
}

// MARK: - Preview (shows in Xcode's Canvas: Editor > Canvas, or Option-Command-Return)

#Preview("Whole app") {
    RootView()
        .environmentObject(AppState())
}
