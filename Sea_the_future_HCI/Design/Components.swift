import SwiftUI
import UIKit

// Building blocks shared by more than one screen. A view used by only one screen
// lives as a private struct in that screen's file instead.

/// Standard layout for a light, scrolling screen.
struct Page<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.foam.ignoresSafeArea())
        .foregroundStyle(Theme.ink)
    }
}

extension View {
    /// White rounded card with a soft shadow.
    func card() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: Theme.ink.opacity(0.08), radius: 12, y: 4)
    }
}

/// A big number with a caption under it, used in rows of stats.
struct StatBox: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Theme.display(24))
                .foregroundStyle(Theme.teal)
            Text(label)
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: Theme.ink.opacity(0.08), radius: 8, y: 3)
    }
}

/// Half-height sheet listing where the figures come from. Shown from S6.
struct SourcesSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Page {
            Text("Sources")
                .font(Theme.display(28))
            Text(SiteData.source)
            Button("Close") { dismiss() }
                .buttonStyle(.app(.primary))
        }
        .presentationDetents([.medium])
        .preferredColorScheme(.light)
    }
}

/// A contribution's photo, cropped to fill its frame. Falls back to the drawn scene when
/// there is no photo (the sample contributions, or when the real camera is off).
struct ContributionPhoto: View {
    let photo: UIImage?

    var body: some View {
        Group {
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
            } else {
                CliffScene()
            }
        }
        .croppedLikePhoto()
    }
}
