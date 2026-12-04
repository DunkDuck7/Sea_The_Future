import SwiftUI

/// The drawn scene and its overlays use a fixed 296 x 496 design space (the paper
/// prototype's size), scaled to fill whatever frame they are given. All coordinates
/// in `CliffScene` and `EpochOverlay` are in this space.
enum SceneGeometry {
    static let size = CGSize(width: 296, height: 496)
    static let aspectRatio = size.width / size.height

    /// Today's cliff edge, left to right.
    static let edge: [CGPoint] = [
        CGPoint(x: 0, y: 298), CGPoint(x: 40, y: 294), CGPoint(x: 80, y: 284), CGPoint(x: 120, y: 282),
        CGPoint(x: 160, y: 272), CGPoint(x: 200, y: 269), CGPoint(x: 240, y: 260), CGPoint(x: 296, y: 253)
    ]

    /// Today's edge moved down the screen (inland) by `dy`, or up (out to sea) if negative.
    static func edge(shiftedBy dy: CGFloat) -> [CGPoint] {
        edge.map { CGPoint(x: $0.x, y: $0.y + dy) }
    }
}

/// Converts design-space coordinates into a canvas of any size.
struct SceneScale {
    let x: CGFloat
    let y: CGFloat

    init(canvas: CGSize) {
        x = canvas.width / SceneGeometry.size.width
        y = canvas.height / SceneGeometry.size.height
    }

    func point(_ px: CGFloat, _ py: CGFloat) -> CGPoint {
        CGPoint(x: px * x, y: py * y)
    }

    func points(_ designPoints: [CGPoint]) -> [CGPoint] {
        designPoints.map { point($0.x, $0.y) }
    }

    func rect(x rx: CGFloat, y ry: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: rx * x, y: ry * y, width: width * x, height: height * y)
    }
}

extension Path {
    /// An open line through the points, in order.
    init(polyline points: [CGPoint]) {
        self.init()
        addLines(points)
    }

    /// A closed shape through the points, in order.
    init(polygon points: [CGPoint]) {
        self.init(polyline: points)
        closeSubpath()
    }
}

extension View {
    /// Keeps the scene's proportions and crops it to fill the frame, like a photo,
    /// instead of stretching it. Used for the small scene pictures. The full-screen
    /// live view still stretches, so its overlays stay lined up with the scene.
    func croppedLikePhoto() -> some View {
        Color.clear
            .overlay {
                self.aspectRatio(SceneGeometry.aspectRatio, contentMode: .fill)
            }
            .clipped()
    }
}
