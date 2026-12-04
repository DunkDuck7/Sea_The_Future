import SwiftUI

/// S4: why cliffs retreat, what is being done about it here, and a way back to see it on the cliff.
struct ExplainView: View {
    @EnvironmentObject private var app: AppState

    private static let reasons = [
        InfoItem(icon: "water.waves", title: "Waves eat the bottom",
                 detail: "Waves chip away at the foot of the cliff until the top has nothing left to sit on."),
        InfoItem(icon: "cloud.rain", title: "Rain makes it heavy",
                 detail: "Wet soil gets heavy and slippery, so chunks slump off the edge."),
        InfoItem(icon: "arrow.up.right", title: "Seas are creeping up",
                 detail: "Higher water means waves hit higher and more often.")
    ]

    /// Illustrative protection at the demo site. The low-fi participant expected to see
    /// "the preventions that have been going on".
    private static let measures = [
        InfoItem(icon: "shield.lefthalf.filled", title: "Rock armour at the foot",
                 detail: "Large boulders at the base of the cliff take the force of the waves, so less rock is worn away."),
        InfoItem(icon: "figure.walk", title: "The path was moved back",
                 detail: "The cliff path was moved inland in \(SiteData.earlierPhotoYear) to keep walkers away from the edge.")
    ]

    var body: some View {
        Page {
            Text("Why cliffs retreat")
                .font(Theme.display(30))
            ForEach(Self.reasons) { item in
                InfoCard(item: item)
            }

            Text("What's being done here")
                .font(.headline)
                .padding(.top, 4)
            ForEach(Self.measures) { item in
                InfoCard(item: item)
            }

            Text(SiteData.source)
                .font(.footnote)
                .foregroundStyle(Theme.mid)
            Button("Show on the cliff") { showOnCliff() }
                .buttonStyle(.app(.primary))
        }
        .navigationTitle("Explain")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Goes back to the live view, moving on to 2050 if needed, so the result of these
    /// processes is visible on the cliff.
    private func showOnCliff() {
        if !app.epoch.isFuture {
            app.epoch = .y2050
        }
        app.returnToLiveView()
    }
}

private struct InfoItem: Identifiable {
    let icon: String
    let title: String
    let detail: String

    var id: String { title }
}

private struct InfoCard: View {
    let item: InfoItem

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: item.icon)
                .font(.title2)
                .foregroundStyle(Theme.teal)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                Text(item.detail)
                    .foregroundStyle(Theme.mid)
            }
        }
        .card()
    }
}

#Preview("S4 Explain") {
    AppPreview(path: [.safety, .live, .explain])
}
