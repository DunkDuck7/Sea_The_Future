import SwiftUI

/// S7: confirmation after "Send to scientists", showing how the photo will be used.
struct ContributionView: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        Page {
            header
            Text("It's now part of the record.")
                .foregroundStyle(Theme.mid)
            beforeAndAfter

            VStack(alignment: .leading, spacing: 6) {
                Text("How scientists use it")
                    .font(.headline)
                Text(SiteData.howPhotosAreUsed)
                    .foregroundStyle(Theme.mid)
            }
            .card()

            HStack(spacing: 8) {
                StatBox(value: "\(app.contributions.count)", label: "your photos")
                StatBox(value: SiteData.photosAtSite, label: "at this site")
                StatBox(value: SiteData.photosUsed, label: "used by scientists")
            }

            NavigationLink("See all my contributions", value: Screen.myContributions)
                .buttonStyle(.app(.outline))
            Button("Back to AR view") { app.returnToLiveView() }
                .buttonStyle(.app(.primary))
        }
        .navigationTitle("Your contribution")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.teal)
            VStack(alignment: .leading) {
                Text("Photo sent")
                    .font(Theme.display(28))
                if let latest = app.contributions.first {
                    Text("Tide \(latest.tide.rawValue) · Waves \(latest.waves.rawValue)")
                        .font(.footnote)
                        .foregroundStyle(Theme.mid)
                }
            }
        }
    }

    /// The earlier photo next to today's, from the same spot.
    private var beforeAndAfter: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                CliffScene()
                    .croppedLikePhoto()
                    .frame(height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                Text("Earlier, \(SiteData.earlierPhotoYear)")
                    .font(.caption)
                    .foregroundStyle(Theme.mid)
            }
            VStack(alignment: .leading, spacing: 4) {
                ContributionPhoto(photo: app.contributions.first?.photo)
                    .frame(height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                Text("You, today")
                    .font(.caption.bold())
            }
        }
    }
}

#Preview("S7 Your contribution") {
    AppPreview(path: [.safety, .live, .contribution])
}
