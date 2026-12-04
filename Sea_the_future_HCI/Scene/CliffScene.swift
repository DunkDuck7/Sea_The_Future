import SwiftUI

/// The drawn scene, or the real camera when "Use real camera" is on in Settings (a
/// prototype-only option). With the camera on, the background is black, like any camera
/// app starting up, so the drawn cliff never flashes through while the camera connects.
/// The drawing stands in for the camera in the Simulator, in previews, and when the
/// camera is off. No ARKit.
struct LiveBackdrop: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        ZStack {
            if app.useCamera {
                Color.black
                CameraFeed()
            } else {
                CliffScene()
            }
        }
    }
}

/// A cliff top with sea, sun, a path, a fence and a house, drawn to fill its frame.
struct CliffScene: View {
    var body: some View {
        Canvas { context, size in
            let painter = CliffPainter(context: context, size: size)
            painter.drawSky()
            painter.drawSea()
            painter.drawGrass()
            painter.drawSunAndCloud()
            painter.drawGlints()
            painter.drawPath()
            painter.drawCliffLip()
            painter.drawFence()
            painter.drawHouse()
        }
        .accessibilityLabel("Live view of a cliff top with the sea, a fence, a path and a house")
    }
}

// MARK: - Drawing

private enum Palette {
    static let skyTop = Color(red: 0.62, green: 0.82, blue: 0.93)
    static let skyBottom = Color(red: 0.93, green: 0.97, blue: 0.98)
    static let seaTop = Color(red: 0.55, green: 0.80, blue: 0.82)
    static let seaBottom = Color(red: 0.07, green: 0.42, blue: 0.52)
    static let grassTop = Color(red: 0.55, green: 0.70, blue: 0.45)
    static let grassBottom = Color(red: 0.36, green: 0.55, blue: 0.34)
    static let sunGlow = Color(red: 1.0, green: 0.96, blue: 0.78)
    static let sun = Color(red: 1.0, green: 0.97, blue: 0.80)
    static let footpath = Color(red: 0.86, green: 0.80, blue: 0.67)
    static let cliffLip = Color(red: 0.34, green: 0.28, blue: 0.20)
    static let fence = Color(red: 0.30, green: 0.24, blue: 0.18)
    static let houseWall = Color(red: 0.97, green: 0.95, blue: 0.90)
    static let roof = Color(red: 0.70, green: 0.36, blue: 0.28)
}

/// Draws each layer of the scene. Coordinates are in `SceneGeometry` design units.
private struct CliffPainter {
    let context: GraphicsContext
    let size: CGSize
    let scale: SceneScale

    init(context: GraphicsContext, size: CGSize) {
        self.context = context
        self.size = size
        self.scale = SceneScale(canvas: size)
    }

    private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        scale.point(x, y)
    }

    private func verticalGradient(_ top: Color, _ bottom: Color, from startY: CGFloat, to endY: CGFloat) -> GraphicsContext.Shading {
        .linearGradient(Gradient(colors: [top, bottom]), startPoint: point(0, startY), endPoint: point(0, endY))
    }

    func drawSky() {
        let sky = Path(CGRect(x: 0, y: 0, width: size.width, height: 212 * scale.y))
        context.fill(sky, with: verticalGradient(Palette.skyTop, Palette.skyBottom, from: 0, to: 210))
    }

    func drawSea() {
        let outline = [point(0, 210), point(296, 210)] + scale.points(SceneGeometry.edge.reversed())
        context.fill(Path(polygon: outline), with: verticalGradient(Palette.seaTop, Palette.seaBottom, from: 210, to: 298))
    }

    func drawGrass() {
        let outline = scale.points(SceneGeometry.edge) + [point(296, 496), point(0, 496)]
        context.fill(Path(polygon: outline), with: verticalGradient(Palette.grassTop, Palette.grassBottom, from: 260, to: 496))
    }

    func drawSunAndCloud() {
        context.fill(Path(ellipseIn: scale.rect(x: 30, y: 148, width: 56, height: 56)),
                     with: .color(Palette.sunGlow.opacity(0.45)))
        context.fill(Path(ellipseIn: scale.rect(x: 42, y: 160, width: 32, height: 32)),
                     with: .color(Palette.sun))
        context.fill(Path(roundedRect: scale.rect(x: 188, y: 138, width: 58, height: 16), cornerRadius: 8),
                     with: .color(.white.opacity(0.85)))
        context.fill(Path(roundedRect: scale.rect(x: 208, y: 128, width: 32, height: 16), cornerRadius: 8),
                     with: .color(.white.opacity(0.85)))
    }

    func drawGlints() {
        let glints: [(x: CGFloat, y: CGFloat, length: CGFloat)] = [(30, 228, 70), (150, 236, 60), (210, 222, 50), (80, 248, 50)]
        for glint in glints {
            let line = Path(polyline: [point(glint.x, glint.y), point(glint.x + glint.length, glint.y)])
            context.stroke(line, with: .color(.white.opacity(0.45)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
    }

    func drawPath() {
        let outline = scale.points([
            CGPoint(x: 70, y: 496), CGPoint(x: 206, y: 496),
            CGPoint(x: 160, y: 282), CGPoint(x: 138, y: 286)
        ])
        context.fill(Path(polygon: outline), with: .color(Palette.footpath))
    }

    func drawCliffLip() {
        context.stroke(Path(polyline: scale.points(SceneGeometry.edge)), with: .color(Palette.cliffLip), lineWidth: 3)
    }

    /// Posts with two rails, leaving a gap where the path meets the edge.
    func drawFence() {
        let posts: [(x: CGFloat, y: CGFloat)] = [(20, 312), (70, 304), (120, 298), (176, 290), (230, 282), (280, 276)]
        for post in posts {
            let line = Path(polyline: [point(post.x, post.y), point(post.x, post.y + 14)])
            context.stroke(line, with: .color(Palette.fence), lineWidth: 2)
        }
        let leftRail = [CGPoint(x: 20, y: 314), CGPoint(x: 70, y: 306), CGPoint(x: 120, y: 300)]
        let rightRail = [CGPoint(x: 176, y: 292), CGPoint(x: 230, y: 284), CGPoint(x: 280, y: 278)]
        for rail in [leftRail, rightRail] {
            context.stroke(Path(polyline: scale.points(rail)), with: .color(Palette.fence), lineWidth: 2)
        }
    }

    func drawHouse() {
        let walls = Path(scale.rect(x: 198, y: 352, width: 56, height: 38))
        context.fill(walls, with: .color(Palette.houseWall))
        context.stroke(walls, with: .color(Theme.ink.opacity(0.6)), lineWidth: 1.2)

        let roof = Path(polygon: scale.points([CGPoint(x: 194, y: 352), CGPoint(x: 226, y: 328), CGPoint(x: 258, y: 352)]))
        context.fill(roof, with: .color(Palette.roof))

        let door = Path(scale.rect(x: 219, y: 368, width: 14, height: 22))
        context.fill(door, with: .color(Theme.ink.opacity(0.55)))
    }
}

#Preview("Cliff scene") {
    CliffScene()
        .ignoresSafeArea()
}
