// xcode: set sdk=iOS

import SwiftUI
import UIKit
import AVFoundation

// The drawn scene stands in for the camera when no camera is available (simulator, or
// the camera switch is off). The overlays are drawn on top in the same 296 x 496 design
// space as the paper prototype, scaled to the screen. No ARKit.

enum Geo {
    static let w: CGFloat = 296
    static let h: CGFloat = 496
    /// Cliff edge today, left to right, in design units.
    static let edge: [CGPoint] = [
        CGPoint(x: 0, y: 298), CGPoint(x: 40, y: 294), CGPoint(x: 80, y: 284), CGPoint(x: 120, y: 282),
        CGPoint(x: 160, y: 272), CGPoint(x: 200, y: 269), CGPoint(x: 240, y: 260), CGPoint(x: 296, y: 253)
    ]
}

private func polyline(_ pts: [CGPoint]) -> Path {
    var p = Path()
    guard let first = pts.first else { return p }
    p.move(to: first)
    for pt in pts.dropFirst() { p.addLine(to: pt) }
    return p
}

private func polygon(_ pts: [CGPoint]) -> Path {
    var p = polyline(pts)
    p.closeSubpath()
    return p
}

// MARK: - Camera (real, shared by S3 and S5)

final class CameraController {
    static let shared = CameraController()
    let session = AVCaptureSession()
    private var users = 0
    private var configured = false

    func acquire() {
        users += 1
        guard users == 1 else { return }
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            guard granted, let self = self else { return }
            DispatchQueue.main.async { self.startIfNeeded() }
        }
    }

    func release() {
        users = max(0, users - 1)
        if users == 0 {
            let s = session
            DispatchQueue.global(qos: .userInitiated).async { s.stopRunning() }
        }
    }

    private func startIfNeeded() {
        guard users > 0 else { return }
        if !configured {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device) else { return }
            session.beginConfiguration()
            if session.canAddInput(input) { session.addInput(input) }
            session.commitConfiguration()
            configured = true
        }
        let s = session
        DispatchQueue.global(qos: .userInitiated).async {
            if !s.isRunning { s.startRunning() }
        }
    }
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    private var active = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        let layer = self.layer as! AVCaptureVideoPreviewLayer
        layer.session = CameraController.shared.session
        layer.videoGravity = .resizeAspectFill
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil, !active {
            active = true
            CameraController.shared.acquire()
        } else if window == nil, active {
            active = false
            CameraController.shared.release()
        }
    }
}

struct CameraPreview: UIViewRepresentable {
    func makeUIView(context: Context) -> PreviewView { PreviewView() }
    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

/// Drawn scene, with the real camera on top when the Settings switch is on.
struct LiveBackdrop: View {
    @EnvironmentObject var app: AppState
    var body: some View {
        ZStack {
            CliffScene()
            if app.useCamera { CameraPreview() }
        }
    }
}

// MARK: - Base scene

struct CliffScene: View {
    var body: some View {
        Canvas { ctx, size in
            let sx = size.width / Geo.w
            let sy = size.height / Geo.h
            func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * sx, y: y * sy) }
            func scaled(_ pts: [CGPoint]) -> [CGPoint] { pts.map { P($0.x, $0.y) } }

            // Sky
            ctx.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 212 * sy)),
                     with: .linearGradient(
                        Gradient(colors: [Color(red: 0.62, green: 0.82, blue: 0.93), Color(red: 0.93, green: 0.97, blue: 0.98)]),
                        startPoint: P(0, 0), endPoint: P(0, 210)))
            // Sea
            let sea = [P(0, 210), P(296, 210)] + scaled(Geo.edge.reversed())
            ctx.fill(polygon(sea),
                     with: .linearGradient(
                        Gradient(colors: [Color(red: 0.55, green: 0.80, blue: 0.82), Color(red: 0.07, green: 0.42, blue: 0.52)]),
                        startPoint: P(0, 210), endPoint: P(0, 298)))
            // Grass
            let grass = scaled(Geo.edge) + [P(296, 496), P(0, 496)]
            ctx.fill(polygon(grass),
                     with: .linearGradient(
                        Gradient(colors: [Color(red: 0.55, green: 0.70, blue: 0.45), Color(red: 0.36, green: 0.55, blue: 0.34)]),
                        startPoint: P(0, 260), endPoint: P(0, 496)))

            // Sun and cloud
            ctx.fill(Path(ellipseIn: CGRect(x: 30 * sx, y: 148 * sy, width: 56 * sx, height: 56 * sy)),
                     with: .color(Color(red: 1.0, green: 0.96, blue: 0.78).opacity(0.45)))
            ctx.fill(Path(ellipseIn: CGRect(x: 42 * sx, y: 160 * sy, width: 32 * sx, height: 32 * sy)),
                     with: .color(Color(red: 1.0, green: 0.97, blue: 0.80)))
            ctx.fill(Path(roundedRect: CGRect(x: 188 * sx, y: 138 * sy, width: 58 * sx, height: 16 * sy), cornerRadius: 8),
                     with: .color(.white.opacity(0.85)))
            ctx.fill(Path(roundedRect: CGRect(x: 208 * sx, y: 128 * sy, width: 32 * sx, height: 16 * sy), cornerRadius: 8),
                     with: .color(.white.opacity(0.85)))

            // Glints on the water
            let glints: [(CGFloat, CGFloat, CGFloat)] = [(30, 228, 70), (150, 236, 60), (210, 222, 50), (80, 248, 50)]
            for (x, y, len) in glints {
                var g = Path()
                g.move(to: P(x, y)); g.addLine(to: P(x + len, y))
                ctx.stroke(g, with: .color(.white.opacity(0.45)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }

            // Path
            ctx.fill(polygon(scaled([CGPoint(x: 70, y: 496), CGPoint(x: 206, y: 496),
                                     CGPoint(x: 160, y: 282), CGPoint(x: 138, y: 286)])),
                     with: .color(Color(red: 0.86, green: 0.80, blue: 0.67)))

            // Cliff lip
            ctx.stroke(polyline(scaled(Geo.edge)), with: .color(Color(red: 0.34, green: 0.28, blue: 0.20)), lineWidth: 3)

            // Fence (gap at the path)
            let posts: [(CGFloat, CGFloat)] = [(20, 312), (70, 304), (120, 298), (176, 290), (230, 282), (280, 276)]
            for (x, y) in posts {
                var post = Path()
                post.move(to: P(x, y)); post.addLine(to: P(x, y + 14))
                ctx.stroke(post, with: .color(Color(red: 0.30, green: 0.24, blue: 0.18)), lineWidth: 2)
            }
            ctx.stroke(polyline(scaled([CGPoint(x: 20, y: 314), CGPoint(x: 70, y: 306), CGPoint(x: 120, y: 300)])),
                       with: .color(Color(red: 0.30, green: 0.24, blue: 0.18)), lineWidth: 2)
            ctx.stroke(polyline(scaled([CGPoint(x: 176, y: 292), CGPoint(x: 230, y: 284), CGPoint(x: 280, y: 278)])),
                       with: .color(Color(red: 0.30, green: 0.24, blue: 0.18)), lineWidth: 2)

            // House
            let body = Path(CGRect(x: 198 * sx, y: 352 * sy, width: 56 * sx, height: 38 * sy))
            ctx.fill(body, with: .color(Color(red: 0.97, green: 0.95, blue: 0.90)))
            ctx.stroke(body, with: .color(Theme.ink.opacity(0.6)), lineWidth: 1.2)
            let roof = polygon(scaled([CGPoint(x: 194, y: 352), CGPoint(x: 226, y: 328), CGPoint(x: 258, y: 352)]))
            ctx.fill(roof, with: .color(Color(red: 0.70, green: 0.36, blue: 0.28)))
            ctx.fill(Path(CGRect(x: 219 * sx, y: 368 * sy, width: 14 * sx, height: 22 * sy)),
                     with: .color(Theme.ink.opacity(0.55)))
        }
        .accessibilityLabel("Live view of a cliff top with the sea, a fence, a path and a house")
    }
}

// MARK: - Overlays for each time

struct EpochOverlay: View {
    let epoch: Epoch

    var body: some View {
        Canvas { ctx, size in
            let sx = size.width / Geo.w
            let sy = size.height / Geo.h
            func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * sx, y: y * sy) }
            func edge(dy: CGFloat) -> [CGPoint] { Geo.edge.map { P($0.x, $0.y + dy) } }

            func label(_ text: String, at p: CGPoint, colour: Color) {
                let r = ctx.resolve(Text(text).font(.caption.bold()).foregroundColor(colour))
                let sz = r.measure(in: size)
                let rect = CGRect(x: p.x, y: p.y - sz.height / 2 - 2, width: sz.width + 14, height: sz.height + 4)
                ctx.fill(Path(roundedRect: rect, cornerRadius: rect.height / 2), with: .color(.white.opacity(0.9)))
                ctx.draw(r, at: CGPoint(x: rect.minX + 7, y: p.y), anchor: .leading)
            }
            func line(_ path: Path, colour: Color, width: CGFloat, dash: [CGFloat] = []) {
                // White halo first so the line reads on sea, sky, grass or a real camera feed.
                ctx.stroke(path, with: .color(.white.opacity(0.85)),
                           style: StrokeStyle(lineWidth: width + 3, lineCap: .round, dash: dash))
                ctx.stroke(path, with: .color(colour),
                           style: StrokeStyle(lineWidth: width, lineCap: .round, dash: dash))
            }
            func band(dy: CGFloat, half: CGFloat, colour: Color) {
                let top = edge(dy: dy - half)
                let bottom = Array(edge(dy: dy + half).reversed())
                ctx.fill(polygon(top + bottom), with: .color(colour.opacity(0.28)))
            }
            func seaLevel() {
                let area = [P(0, 232), P(296, 232), P(296, 253), P(0, 298)]
                ctx.fill(polygon(area), with: .color(Theme.teal.opacity(0.25)))
                var l = Path()
                l.move(to: P(0, 232)); l.addLine(to: P(296, 232))
                line(l, colour: Theme.teal, width: 2, dash: [6, 4])
                label("Sea +\(SiteData.seaRise) cm", at: P(8, 222), colour: Theme.teal)
            }

            // Today's edge, shown for every time so the lines have something to compare with.
            line(polyline(edge(dy: 0)), colour: Theme.ink, width: 2, dash: [3, 5])
            label("Edge today", at: P(8, 318), colour: Theme.ink)

            switch epoch {
            case .now:
                break
            case .past:
                line(polyline(edge(dy: -30)), colour: Theme.ink, width: 4, dash: [0.1, 8])
                label("Past edge", at: P(8, 252), colour: Theme.ink)
            case .y2050:
                seaLevel()
                band(dy: 52, half: 9, colour: Theme.teal)
                line(polyline(edge(dy: 52)), colour: Theme.teal, width: 3, dash: [10, 6])
                label("Likely edge, 2050", at: P(8, 376), colour: Theme.teal)
            case .y2100:
                seaLevel()
                band(dy: 101, half: 14, colour: Theme.coral)
                line(polyline(edge(dy: 101)), colour: Theme.coral, width: 4)
                label("Likely edge, 2100", at: P(150, 400), colour: Theme.coral)
                // House at risk flag
                label("House at risk", at: P(170, 307), colour: Theme.coral)
                var leader = Path()
                leader.move(to: P(226, 316)); leader.addLine(to: P(226, 327))
                line(leader, colour: Theme.coral, width: 1.5)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Cross-fades between the overlays. For Higher emissions the future lines slide
/// further inland (down the screen), like the paper Wizard-of-Oz move.
struct OverlayStack: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        let higher = app.emissions == .higher
        ZStack {
            EpochOverlay(epoch: .now).opacity(app.epoch == .now ? 1 : 0)
            EpochOverlay(epoch: .past).opacity(app.epoch == .past ? 1 : 0)
            EpochOverlay(epoch: .y2050).opacity(app.epoch == .y2050 ? 1 : 0)
                .offset(y: higher ? 14 : 0)
            EpochOverlay(epoch: .y2100).opacity(app.epoch == .y2100 ? 1 : 0)
                .offset(y: higher ? 24 : 0)
        }
        .animation(.easeInOut(duration: 0.3), value: app.epoch)
        .animation(.easeInOut(duration: 0.3), value: app.emissions)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Overlay showing the cliff edge for \(app.epoch.label), \(app.emissions.rawValue) emissions")
    }
}
