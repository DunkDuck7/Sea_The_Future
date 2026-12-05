import SwiftUI

/// Cross-fades between the overlay for each timeline stop. Under higher emissions the
/// future lines slide further inland (down the screen), like the paper Wizard-of-Oz move.
/// Only the projection moves: today's edge, the sea level and the house label stay put.
struct OverlayStack: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        // Real camera: straight lines, fitted by hand. Drawn scene: lines follow the drawn cliff.
        let alignment: OverlayAlignment? = app.useCamera
            ? OverlayAlignment(offset: app.overlayOffset, scale: app.overlayScale, rotation: app.overlayRotation)
            : nil

        ZStack {
            ForEach(Epoch.allCases) { epoch in
                ZStack {
                    EpochOverlay(epoch: epoch, layer: .reference, alignment: alignment)
                    EpochOverlay(epoch: epoch, layer: .projection, alignment: alignment)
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
    /// Set in real-camera mode: lines are drawn straight and moved, resized and rotated
    /// to fit the real edge. nil for the drawn scene.
    var alignment: OverlayAlignment? = nil

    var body: some View {
        Canvas { context, size in
            alignment?.apply(to: &context, size: size)
            let painter = OverlayPainter(context: context, size: size, straight: alignment != nil)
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
        painter.label("Edge today", at: painter.labelPoint(x: 8, drawnY: 318, belowEdge: 20, shift: 0), colour: Theme.ink)
        if epoch.isFuture {
            painter.seaLevel(for: epoch)
        }
        // There is no house in a real camera view, so the label only appears on the drawn scene.
        if epoch == .y2100, alignment == nil {
            painter.houseAtRisk()
        }
    }

    private func drawProjection(with painter: OverlayPainter) {
        switch epoch {
        case .now:
            break
        case .y1950, .y2000:
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.ink, width: 4, dash: [0.1, 8])
            painter.label("Edge in \(epoch.label)",
                          at: painter.labelPoint(x: 8, drawnY: 282 + epoch.edgeShift, belowEdge: -16, shift: epoch.edgeShift),
                          colour: Theme.ink)
        case .y2050:
            painter.band(shift: epoch.edgeShift, halfWidth: 9, colour: Theme.teal)
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.teal, width: 3, dash: [10, 6])
            painter.label("Likely edge, 2050",
                          at: painter.labelPoint(x: 8, drawnY: 376, belowEdge: 26, shift: epoch.edgeShift),
                          colour: Theme.teal)
        case .y2100:
            painter.band(shift: epoch.edgeShift, halfWidth: 14, colour: Theme.coral)
            painter.edgeLine(shift: epoch.edgeShift, colour: Theme.coral, width: 4)
            painter.label("Likely edge, 2100",
                          at: painter.labelPoint(x: 150, drawnY: 400, belowEdge: 25, shift: epoch.edgeShift),
                          colour: Theme.coral)
        }
    }
}

// MARK: - Drawing

/// How the overlay is fitted to the real camera image: moved, resized and rotated about
/// the centre of the screen. Applied inside the drawing, so long lines still reach both
/// sides of the screen at any size or angle.
struct OverlayAlignment {
    var offset: CGSize
    var scale: CGFloat
    var rotation: Double

    func apply(to context: inout GraphicsContext, size: CGSize) {
        context.translateBy(x: size.width / 2 + offset.width, y: size.height / 2 + offset.height)
        context.rotate(by: .degrees(rotation))
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -size.width / 2, y: -size.height / 2)
    }
}

/// Draws overlay lines, bands and labels. Coordinates are in `SceneGeometry` design units.
/// With `straight` (real-camera mode) every edge is a straight horizontal line that runs
/// far past both sides of the screen; otherwise edges follow the drawn cliff.
private struct OverlayPainter {
    /// Average height of the drawn cliff edge, used for the straight lines.
    private static let straightEdgeY: CGFloat = 276
    /// How far straight lines run past each side of the scene, so they still reach the
    /// screen edges when the overlay is shrunk or rotated.
    private static let reach: CGFloat = 3000

    let context: GraphicsContext
    let size: CGSize
    let scale: SceneScale
    let straight: Bool

    init(context: GraphicsContext, size: CGSize, straight: Bool) {
        self.context = context
        self.size = size
        self.scale = SceneScale(canvas: size)
        self.straight = straight
    }

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        scale.point(x, y)
    }

    /// Where a label goes: its original spot on the drawn scene, or the same distance
    /// above or below the straight line in real-camera mode.
    func labelPoint(x: CGFloat, drawnY: CGFloat, belowEdge: CGFloat, shift: CGFloat) -> CGPoint {
        point(x, straight ? Self.straightEdgeY + shift + belowEdge : drawnY)
    }

    private func edge(shift: CGFloat) -> [CGPoint] {
        guard straight else {
            return scale.points(SceneGeometry.edge(shiftedBy: shift))
        }
        let y = Self.straightEdgeY + shift
        return [point(-Self.reach, y), point(SceneGeometry.size.width + Self.reach, y)]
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
        let left: CGFloat = straight ? -Self.reach : 0
        let right: CGFloat = straight ? SceneGeometry.size.width + Self.reach : SceneGeometry.size.width
        let area = straight
            ? [point(left, 232), point(right, 232), point(right, Self.straightEdgeY), point(left, Self.straightEdgeY)]
            : [point(0, 232), point(296, 232), point(296, 253), point(0, 298)]
        context.fill(Path(polygon: area), with: .color(Theme.teal.opacity(0.25)))
        line(Path(polyline: [point(left, 232), point(right, 232)]), colour: Theme.teal, width: 2, dash: [6, 4])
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
