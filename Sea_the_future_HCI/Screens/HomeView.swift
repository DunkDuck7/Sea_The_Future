import SwiftUI

/// S1: the landing screen.
struct HomeView: View {
    var body: some View {
        ZStack {
            background

            VStack(spacing: 14) {
                Spacer()
                Text(SiteData.appName)
                    .font(Theme.display(44))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(SiteData.tagline)
                    .font(.title3)
                    .foregroundStyle(Theme.seafoam)
                Text(SiteData.purpose)
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                Spacer()
                NavigationLink("Live AR View", value: Screen.safety)
                    .buttonStyle(.app(.onDark))
                NavigationLink("How it works?", value: Screen.howItWorks)
                    .buttonStyle(.app(.onDarkOutline))
                NavigationLink("My contributions", value: Screen.myContributions)
                    .buttonStyle(.app(.onDarkOutline))
                NavigationLink("Settings", value: Screen.settings)
                    .buttonStyle(.app(.onDarkOutline))
                Spacer().frame(height: 20)
            }
            .padding(24)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Navy-to-teal gradient with two soft waves along the bottom.
    private var background: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Theme.ink, Theme.teal], startPoint: .top, endPoint: .bottom)
            Wave(amplitude: 14, phase: 0)
                .fill(Color.white.opacity(0.08))
                .frame(height: 160)
                .offset(y: 40)
            Wave(amplitude: 10, phase: 2)
                .fill(Color.white.opacity(0.08))
                .frame(height: 120)
                .offset(y: 30)
        }
        .ignoresSafeArea()
    }
}

/// A filled sine wave across the bottom of its frame.
private struct Wave: Shape {
    var amplitude: CGFloat
    var phase: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        var x: CGFloat = 0
        while x <= rect.width {
            let y = rect.midY + sin(x / rect.width * 2 * .pi * 1.5 + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
            x += 4
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview("S1 Home") {
    AppPreview()
}
