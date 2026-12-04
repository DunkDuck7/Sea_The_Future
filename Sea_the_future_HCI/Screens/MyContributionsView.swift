import SwiftUI

/// S11: every photo the user has sent, and whether scientists have used it.
/// Reached from Home, or from S7 after sending a photo.
struct MyContributionsView: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        Page {
            HStack(spacing: 8) {
                StatBox(value: "\(app.contributions.count)", label: "photos sent")
                StatBox(value: "\(app.usedContributionCount)", label: "used by scientists")
            }
            ForEach(app.contributions) { contribution in
                ContributionRow(contribution: contribution)
            }
            Text("Used means scientists have included it in their review.")
                .font(.footnote)
                .foregroundStyle(Theme.mid)
            // Only offered when the live view is behind this screen. From Home, Back is enough.
            if app.path.contains(.live) {
                Button("Back to AR view") { app.returnToLiveView() }
                    .buttonStyle(.app(.primary))
            }
        }
        .navigationTitle("My contributions")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ContributionRow: View {
    let contribution: Contribution

    var body: some View {
        HStack(spacing: 12) {
            CliffScene()
                .croppedLikePhoto()
                .frame(width: 64, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(contribution.date) · \(contribution.site)")
                    .font(.subheadline.bold())
                Text("Tide \(contribution.tide.rawValue) · Waves \(contribution.waves.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(Theme.mid)
            }
            Spacer()
            Text(contribution.used ? "Used" : "Pending")
                .font(.footnote.bold())
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(contribution.used ? Theme.seafoam : Theme.sand, in: Capsule())
        }
        .card()
    }
}

#Preview("S11 My contributions, from Home") {
    AppPreview(path: [.myContributions])
}

#Preview("S11 My contributions, after sending") {
    AppPreview(path: [.safety, .live, .contribution, .myContributions])
}
