/// One case per screen after Home (S1). The S-numbers match the paper prototype.
///
/// To add a screen: add a case here, map it to a view in `RootView.destination(for:)`,
/// and push it with `NavigationLink(value:)` or by appending to `AppState.path`.
enum Screen: Hashable {
    case safety          // S2
    case live            // S3 (S8, the edge warning, is an overlay on this screen)
    case explain         // S4
    case addPhoto        // S5
    case howSure         // S6
    case contribution    // S7
    case howItWorks      // S9
    case settings        // S10
    case myContributions // S11
}
