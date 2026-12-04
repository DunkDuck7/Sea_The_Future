import SwiftUI

/// S3: the live view, with the cliff overlays, emissions picker, tool rail and time
/// slider. S8, the edge warning, appears on top of this screen.
struct LiveARView: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss

    /// The overlay's offset when the current drag began.
    @State private var dragStartShift: CGFloat = 0

    var body: some View {
        ZStack {
            LiveBackdrop()
                .ignoresSafeArea()
            OverlayStack()
                .offset(y: app.useCamera ? app.overlayShift : 0)
                .ignoresSafeArea()
            horizonDragArea

            VStack(alignment: .leading, spacing: 10) {
                topBar
                HStack(alignment: .top) {
                    scenarioControls
                    Spacer()
                    toolRail
                }
                Spacer()
                if app.epoch.isFuture {
                    // Spacers either side centre the chip without widening its touch area,
                    // so drags beside it still reach the horizon drag area underneath.
                    HStack {
                        Spacer()
                        predictionChip
                        Spacer()
                    }
                }
                if app.useCamera {
                    horizonHint
                }
                TimeSlider()
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)

            if app.showEdgeWarning {
                EdgeWarning()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Parts

    /// With the real camera on, dragging the background moves the lines up or down so
    /// they can be lined up with the real horizon (manual registration).
    private var horizonDragArea: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { drag in
                        if app.useCamera {
                            app.overlayShift = dragStartShift + drag.translation.height
                        }
                    }
                    .onEnded { _ in
                        dragStartShift = app.overlayShift
                    }
            )
    }

    private var topBar: some View {
        HStack(spacing: 4) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Back")

            Text(SiteData.site)
                .font(.headline)
            Spacer()
            HStack(spacing: 5) {
                Circle()
                    .fill(Theme.teal)
                    .frame(width: 8, height: 8)
                Text("Matched to site")
                    .font(.caption)
                    .foregroundStyle(Theme.mid)
            }
            .padding(.trailing, 10)
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .foregroundStyle(Theme.ink)
    }

    private var scenarioControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            edgeDistancePill
            Text("If emissions are:")
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(.regularMaterial, in: Capsule())
                .foregroundStyle(Theme.ink)
            Picker("Emissions", selection: $app.emissions) {
                ForEach(Emissions.allCases) { emissions in
                    Text(emissions.rawValue).tag(emissions)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 180)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    /// Press and hold is the facilitator's trigger for the S8 edge warning.
    private var edgeDistancePill: some View {
        Text("Edge: \(SiteData.edgeDistance) \(app.units.symbol) ahead")
            .font(.subheadline.bold())
            .padding(.horizontal, 14)
            .frame(minHeight: 38)
            .background(Theme.ink, in: Capsule())
            .foregroundStyle(.white)
            .onLongPressGesture(minimumDuration: 0.6) {
                app.showEdgeWarning = true
                if app.vibrate { Haptics.warn() }
            }
            .accessibilityHint("Press and hold to show the edge warning")
    }

    private var toolRail: some View {
        VStack(spacing: 8) {
            NavigationLink(value: Screen.explain) {
                ToolRailLabel(icon: "info.circle", text: "Explain")
            }
            NavigationLink(value: Screen.addPhoto) {
                ToolRailLabel(icon: "camera", text: "Log photo")
            }
            NavigationLink(value: Screen.howSure) {
                ToolRailLabel(icon: "scope", text: "How sure?")
            }
        }
    }

    /// Shown for 2050 and 2100. Puts the likely range, and the way into How sure?, where
    /// people are looking: the low-fi participant could not find How sure? on the side rail.
    private var predictionChip: some View {
        let range = SiteData.likelyRetreat(by: app.epoch, app.emissions)
        return NavigationLink(value: Screen.howSure) {
            HStack(spacing: 6) {
                Text("Edge \(range.low)–\(range.high) \(app.units.symbol) closer by \(range.year)")
                Text("How sure?")
                    .bold()
                Image(systemName: "chevron.right")
                    .font(.caption2.bold())
            }
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.regularMaterial, in: Capsule())
            .foregroundStyle(Theme.ink)
        }
        .accessibilityHint("Opens how sure this prediction is")
    }

    private var horizonHint: some View {
        Text("Drag up or down to match the lines to the real horizon")
            .font(.caption.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: Capsule())
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
    }
}

/// An icon-and-word tile in the right-hand tool rail.
private struct ToolRailLabel: View {
    let icon: String
    let text: String

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .semibold))
            Text(text)
                .font(.caption.bold())
                .minimumScaleFactor(0.8)
                .lineLimit(1)
        }
        .frame(width: 68, height: 58)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .foregroundStyle(Theme.ink)
    }
}

#Preview("S3 Live AR view") {
    AppPreview(path: [.safety, .live])
}
