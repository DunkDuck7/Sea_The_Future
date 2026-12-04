import SwiftUI

/// The slider along the bottom of the live view. Drag the handle to move through the
/// timeline stops in `Epoch`, from 1950 to 2100.
struct TimeSlider: View {
    @EnvironmentObject private var app: AppState

    private let stops = Epoch.allCases

    var body: some View {
        VStack(spacing: 2) {
            track
                .frame(height: 44)
            labels
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .foregroundStyle(Theme.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time slider")
        .accessibilityValue(app.epoch.accessibilityName)
        .accessibilityAdjustableAction { direction in
            let next = app.epoch.rawValue + (direction == .increment ? 1 : -1)
            if let epoch = Epoch(rawValue: next) {
                app.epoch = epoch
            }
        }
    }

    private var track: some View {
        GeometryReader { geo in
            let layout = TrackLayout(width: geo.size.width, stopCount: stops.count)
            let midY = geo.size.height / 2
            let handleX = layout.x(for: app.epoch)

            ZStack {
                Capsule()
                    .fill(Theme.ink.opacity(0.18))
                    .frame(width: layout.usableWidth, height: 6)
                    .position(x: geo.size.width / 2, y: midY)
                Capsule()
                    .fill(Theme.teal)
                    .frame(width: max(handleX - layout.inset, 0), height: 6)
                    .position(x: layout.inset + max(handleX - layout.inset, 0) / 2, y: midY)
                ForEach(stops) { stop in
                    Circle()
                        .fill(Color.white)
                        .overlay(Circle().stroke(Theme.ink.opacity(0.35), lineWidth: 1.5))
                        .frame(width: 12, height: 12)
                        .position(x: layout.x(for: stop), y: midY)
                }
                Circle()
                    .fill(Theme.ink)
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
                    .frame(width: 32, height: 32)
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                    .position(x: handleX, y: midY)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        select(layout.nearestStop(to: drag.location.x))
                    }
            )
        }
    }

    private var labels: some View {
        HStack(spacing: 0) {
            ForEach(stops) { stop in
                Text(stop.label)
                    .font(.subheadline.weight(stop == app.epoch ? .bold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func select(_ stop: Epoch) {
        guard stop != app.epoch else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            app.epoch = stop
        }
        if app.vibrate { Haptics.tick() }
    }
}

/// Where each stop sits along the track. Stops line up with the centres of the
/// equal-width labels underneath, so each end is inset by half a label's width.
private struct TrackLayout {
    let width: CGFloat
    let stopCount: Int

    var inset: CGFloat {
        width / CGFloat(stopCount * 2)
    }

    var usableWidth: CGFloat {
        width - inset * 2
    }

    func x(for stop: Epoch) -> CGFloat {
        inset + usableWidth * CGFloat(stop.rawValue) / CGFloat(stopCount - 1)
    }

    func nearestStop(to x: CGFloat) -> Epoch {
        guard usableWidth > 0 else { return .now }
        let fraction = min(max((x - inset) / usableWidth, 0), 1)
        let index = Int((fraction * CGFloat(stopCount - 1)).rounded())
        return Epoch(rawValue: index) ?? .now
    }
}

#Preview("Time slider") {
    TimeSlider()
        .padding()
        .background(Theme.seafoam)
        .environmentObject(AppState())
        .preferredColorScheme(.light)
}
