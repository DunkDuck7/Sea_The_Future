import SwiftUI

/// S4: why cliffs retreat, in three cards.
struct ExplainView: View {
    private static let reasons = [
        Reason(icon: "water.waves", title: "Waves eat the bottom",
               detail: "Waves chip away at the foot of the cliff until the top has nothing left to sit on."),
        Reason(icon: "cloud.rain", title: "Rain makes it heavy",
               detail: "Wet soil gets heavy and slippery, so chunks slump off the edge."),
        Reason(icon: "arrow.up.right", title: "Seas are creeping up",
               detail: "Higher water means waves hit higher and more often.")
    ]

    var body: some View {
        Page {
            Text("Why cliffs retreat")
                .font(Theme.display(30))
            ForEach(Self.reasons) { reason in
                ReasonCard(reason: reason)
            }
            Text(SiteData.source)
                .font(.footnote)
                .foregroundStyle(Theme.mid)
        }
        .navigationTitle("Explain")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Reason: Identifiable {
    let icon: String
    let title: String
    let detail: String

    var id: String { title }
}

private struct ReasonCard: View {
    let reason: Reason

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: reason.icon)
                .font(.title2)
                .foregroundStyle(Theme.teal)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(reason.title)
                    .font(.headline)
                Text(reason.detail)
                    .foregroundStyle(Theme.mid)
            }
        }
        .card()
    }
}

#Preview("S4 Explain") {
    AppPreview(path: [.safety, .live, .explain])
}
