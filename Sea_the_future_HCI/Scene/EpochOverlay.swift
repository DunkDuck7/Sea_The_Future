import SwiftUI

/// Cross-fades between the overlay for each timeline stop. Under higher emissions the
/// future lines slide further inland (down the screen), like the paper Wizard-of-Oz move.
/// Only the projection moves: today's edge, the sea level and the house label stay put.
struct OverlayStack: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        ZStack {
            ForEach(Epoch.allCases) { epoch in
                ZStack {
                    EpochOverlay(epoch: epoch, layer: .reference)
                    EpochOverlay(epoch: epoch, layer: .projection)
                        .offset(y: app.emissions == .higher ? epoch.higherEmissionsOffset : 0)
                }
                .opacity(epoch == app.epoch ? 1 : 0)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: app.epoch)
        .animation(.easeInOut(duration: 0.3), value: app.emissions)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Overlay showing the cliff edge for \(app.epoch.accessibilityName), \(app.emissions.rawValue) emissions")
    }
}

/// The lines and labels drawn over the scene for one timeline stop, split into two layers
/// so the emissions setting can move the projection without moving today's edge.
struct EpochOverlay: View {
    enum Layer {
        /// Things that never move with emissions: today's edge, the sea level and the house label.
        case reference
        /// The past or future edge, its shaded range and its label.
        case projection
    }

    let epoch: Epoch
    let layer: Layer

    var body: some View {
        Canvas { context, size in
            let painter = OverlayPainter(context: context, size: size)
            switch layer {
            case .reference: drawReference(with: painter)
            case .projection: drawProjection(with: painter)
            }
        }
        .allowsHitTesting(false)
    }

    private func drawReference(with painter: OverlayPainter) {
        // Today's edge appears at every stop so the other lines have something to compare with.
        painter.edgeLine(shift: 0, colour: Theme.ink, width: 2, dash: [3, 5])
        painter.label("Edge today", at: painter.point(8, 318), colour: Theme.ink)
        if epoch.isFuture {
            painter.seaLevel(for: epoch)
        }
        if epoch == .y2100 {
            painter.houseAtRisk()
        }
    }

    private func drawProjection(with painter: OverlayPainter) {
        switch epoch {
        case .now:
            break
        case .y1950, .y2000:
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.ink, width: 4, dash: [0.1, 8])
            painter.label("Edge in \(epoch.label)", at: painter.point(8, 282 + epoch.edgeShift), colour: Theme.ink)
        case .y2050:
            painter.band(shift: epoch.edgeShift, halfWidth: 9, colour: Theme.teal)
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.teal, width: 3, dash: [10, 6])
            painter.label("Likely edge, 2050", at: painter.point(8, 376), colour: Theme.teal)
        case .y2100:
            painter.band(shift: epoch.edgeShift, halfWidth: 14, colour: Theme.coral)
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.coral, width: 4)
            painter.label("Likely edge, 2100", at: painter.point(150, 400), colour: Theme.coral)
        }
    }
}

// MARK: - Drawing

/// Draws overlay lines, bands and labels. Coordinates are in `SceneGeometry` design units.
private struct OverlayPainter {
    let context: GraphicsContext
    let size: CGSize
    let scale: SceneScale

    init(context: GraphicsContext, size: CGSize) {
        self.context = context
        self.size = size
        self.scale = SceneScale(canvas: size)
    }

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        scale.point(x, y)
    }

    private func edge(shift: CGFloat) -> [CGPoint] {
        scale.points(SceneGeometry.edge(shiftedBy: shift))
    }

    /// A line with a white halo underneath, so it reads on sea, sky, grass or a real camera feed.
    func line(_ path: Path, colour: Color, width: CGFloat, dash: [CGFloat] = []) {
        context.stroke(path, with: .color(.white.opacity(0.85)),
                       style: StrokeStyle(lineWidth: width + 3, lineCap: .round, dash: dash))
        context.stroke(path, with: .color(colour),
                       style: StrokeStyle(lineWidth: width, lineCap: .round, dash: dash))
    }

    /// Today's edge moved by `shift` design units.
    func edgeLine(shift: CGFloat, colour: Color, width: CGFloat, dash: [CGFloat] = []) {
        line(Path(polyline: edge(shift: shift)), colour: colour, width: width, dash: dash)
    }

    /// A white pill with coloured text, starting at `point` and centred on it vertically.
    func label(_ text: String, at point: CGPoint, colour: Color) {
        let resolved = context.resolve(Text(text).font(.caption.bold()).foregroundStyle(colour))
        let textSize = resolved.measure(in: size)
        let pill = CGRect(x: point.x, y: point.y - textSize.height / 2 - 2,
                          width: textSize.width + 14, height: textSize.height + 4)
        context.fill(Path(roundedRect: pill, cornerRadius: pill.height / 2), with: .color(.white.opacity(0.9)))
        context.draw(resolved, at: CGPoint(x: pill.minX + 7, y: point.y), anchor: .leading)
    }

    /// A soft band either side of a future edge, showing the range it could fall in.
    func band(shift: CGFloat, halfWidth: CGFloat, colour: Color) {
        let top = edge(shift: shift - halfWidth)
        let bottom = Array(edge(shift: shift + halfWidth).reversed())
        context.fill(Path(polygon: top + bottom), with: .color(colour.opacity(0.28)))
    }

    /// The raised sea level, shown for future stops.
    func seaLevel(for epoch: Epoch) {
        let area = [point(0, 232), point(296, 232), point(296, 253), point(0, 298)]
        context.fill(Path(polygon: area), with: .color(Theme.teal.opacity(0.25)))
        line(Path(polyline: [point(0, 232), point(296, 232)]), colour: Theme.teal, width: 2, dash: [6, 4])
        label("Sea \(SiteData.seaRiseCentimetres(by: epoch)) cm higher than today", at: point(8, 222), colour: Theme.teal)
    }

    /// Flags the house as at risk, with a short leader line down to its roof.
    func houseAtRisk() {
        label("House at risk", at: point(170, 307), colour: Theme.coral)
        line(Path(polyline: [point(226, 316), point(226, 327)]), colour: Theme.coral, width: 1.5)
    }
}

#Preview("Overlay, 1950") {
    ZStack {
        CliffScene()
        EpochOverlay(epoch: .y1950, layer: .reference)
        EpochOverlay(epoch: .y1950, layer: .projection)
    }
    .ignoresSafeArea()
}

#Preview("Overlay, 2100") {
    ZStack {
        CliffScene()
        EpochOverlay(epoch: .y2100, layer: .reference)
        EpochOverlay(epoch: .y2100, layer: .projection)
    }
    .ignoresSafeArea()
}
