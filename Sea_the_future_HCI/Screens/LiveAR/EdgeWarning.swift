import SwiftUI

/// S8: "Step back" warning shown over the live view. A facilitator triggers it by
/// pressing and holding the "Edge: 9 m ahead" pill.
struct EdgeWarning: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.coral)
                Text("Step back")
                    .font(Theme.display(28))
                Text("You're about \(SiteData.warnDistance) \(app.units.symbol) from the edge. Cliffs can give way without warning.")
                    .multilineTextAlignment(.center)
                Button("I've moved back") {
                    app.showEdgeWarning = false
                }
                .buttonStyle(.app(.primary))
            }
            .padding(22)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
            .foregroundStyle(Theme.ink)
            .padding(24)
        }
        .accessibilityAddTraits(.isModal)
    }
}

#Preview("S8 Edge warning") {
    AppPreview(path: [.safety, .live]) { app in
        app.showEdgeWarning = true
    }
}
