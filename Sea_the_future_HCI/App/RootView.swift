import SwiftUI

/// Hosts the navigation stack. Every screen after Home is pushed by appending a
/// `Screen` to `AppState.path`, so the whole flow is controlled from one place.
struct RootView: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        NavigationStack(path: $app.path) {
            HomeView()
                .navigationDestination(for: Screen.self) { screen in
                    destination(for: screen)
                }
        }
        .fontDesign(.rounded)
        .dynamicTypeSize(app.textSize.dynamicTypeSize)
        .tint(Theme.ink)
        // The design uses fixed light colours, so dark mode is not supported.
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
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

#Preview("Whole app") {
    AppPreview()
}
