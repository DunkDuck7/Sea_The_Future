import SwiftUI

/// S6: how far the edge could move by 2050, and how certain that is.
struct HowSureView: View {
    @EnvironmentObject private var app: AppState
    @State private var showSources = false

    var body: some View {
        let range = SiteData.likelyRetreatBy2050(app.emissions)

        Page {
            Text("By 2050 the edge could be about")
                .foregroundStyle(Theme.mid)
            Text("\(range.low) to \(range.high) \(app.units.symbol) closer")
                .font(Theme.display(38))
            Text("\(app.emissions.rawValue) emissions scenario")
                .font(.subheadline.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Theme.seafoam, in: Capsule())

            RetreatRuler(emissions: app.emissions, range: range)

            Text("What could change this")
                .font(.headline)
            Label("How much carbon we emit", systemImage: "circle.fill")
                .labelStyle(BulletStyle())
            Label("Big storms", systemImage: "circle.fill")
                .labelStyle(BulletStyle())
            Label("The rock and soil here", systemImage: "circle.fill")
                .labelStyle(BulletStyle())
            Text("\(SiteData.source) A best guess, not a promise.")
                .font(.footnote)
                .foregroundStyle(Theme.mid)
        }
        .navigationTitle("How sure?")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button("See sources") { showSources = true }
                .buttonStyle(.app(.outline))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Theme.foam)
        }
        .sheet(isPresented: $showSources) {
            SourcesSheet()
        }
    }
}

/// Ruler from today's edge (left) to further inland (right), with the likely range highlighted.
private struct RetreatRuler: View {
    let emissions: Emissions
    let range: RetreatRange

    /// Start and end of the highlight, as fractions of the ruler's width.
    private var highlight: (from: CGFloat, to: CGFloat) {
        switch emissions {
        case .lower: return (from: 0.28, to: 0.60)
        case .higher: return (from: 0.42, to: 0.84)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(Theme.ink.opacity(0.15))
                    .frame(height: 10)
                    .offset(y: 30)
                Capsule()
                    .fill(Theme.teal)
                    .frame(width: width * (highlight.to - highlight.from), height: 10)
                    .offset(x: width * highlight.from, y: 30)
                Text("Probably here")
                    .font(.caption.bold())
                    .foregroundStyle(Theme.teal)
                    .offset(x: width * highlight.from, y: 6)
                Text("Today")
                    .font(.caption.bold())
                    .offset(y: 52)
                Text(range.low)
                    .font(.caption.bold())
                    .offset(x: width * highlight.from, y: 52)
                Text(range.high)
                    .font(.caption.bold())
                    .offset(x: width * highlight.to, y: 52)
            }
        }
        .frame(height: 76)
        .animation(.easeInOut, value: emissions)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ruler from today to further inland, with the likely range highlighted")
    }
}

/// A small teal dot before each line, for short bulleted lists.
private struct BulletStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            configuration.icon
                .font(.system(size: 6))
                .foregroundStyle(Theme.teal)
            configuration.title
        }
    }
}

#Preview("S6 How sure?") {
    AppPreview(path: [.safety, .live, .howSure])
}
