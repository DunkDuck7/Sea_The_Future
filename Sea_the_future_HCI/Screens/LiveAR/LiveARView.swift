import SwiftUI

/// S3: the live view, with the cliff overlays, emissions picker, tool rail and time
/// slider. S8, the edge warning, appears on top of this screen.
struct LiveARView: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss

    /// The overlay's alignment when the current drag, pinch or twist began.
    @State private var offsetAtStart: CGSize = .zero
    @State private var scaleAtStart: CGFloat = 1
    @State private var rotationAtStart: Double = 0

    var body: some View {
        ZStack {
            LiveBackdrop()
                .ignoresSafeArea()
            OverlayStack()
                .scaleEffect(app.useCamera ? app.overlayScale : 1)
                .rotationEffect(.degrees(app.useCamera ? app.overlayRotation : 0))
                .offset(app.useCamera ? app.overlayOffset : .zero)
                .ignoresSafeArea()
            alignmentArea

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
        .onAppear {
            offsetAtStart = app.overlayOffset
            scaleAtStart = app.overlayScale
            rotationAtStart = app.overlayRotation
        }
    }

    // MARK: Parts

    /// With the real camera on, drag to move the lines, pinch to resize them and twist to
    /// rotate them, so they can be fitted to a real edge (manual registration). A full
    /// build would do this automatically with AR tracking and GPS.
    private var alignmentArea: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(alignDrag)
            .simultaneousGesture(alignPinch)
            .simultaneousGesture(alignTwist)
    }

    private var alignDrag: some Gesture {
        DragGesture()
            .onChanged { drag in
                guard app.useCamera else { return }
                app.overlayOffset = CGSize(
                    width: offsetAtStart.width + drag.translation.width,
                    height: offsetAtStart.height + drag.translation.height
                )
            }
            .onEnded { _ in
                offsetAtStart = app.overlayOffset
            }
    }

    private var alignPinch: some Gesture {
        MagnifyGesture()
            .onChanged { pinch in
                guard app.useCamera else { return }
                app.overlayScale = min(max(scaleAtStart * pinch.magnification, 0.5), 2.5)
            }
            .onEnded { _ in
                scaleAtStart = app.overlayScale
            }
    }

    private var alignTwist: some Gesture {
        RotateGesture()
            .onChanged { twist in
                guard app.useCamera else { return }
                app.overlayRotation = rotationAtStart + twist.rotation.degrees
            }
            .onEnded { _ in
                rotationAtStart = app.overlayRotation
            }
    }

    private func resetAlignment() {
        app.resetOverlayAlignment()
        offsetAtStart = .zero
        scaleAtStart = 1
        rotationAtStart = 0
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
        HStack(spacing: 10) {
            Text("Drag, pinch or twist to fit the lines to the real edge")
                .font(.caption.bold())
            if app.isOverlayAligned {
                Button("Reset") { resetAlignment() }
                    .font(.caption.bold())
                    .foregroundStyle(Theme.teal)
            }
        }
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
