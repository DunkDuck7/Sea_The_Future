import SwiftUI

/// The app's full-width rounded button. Works on `Button` and on `NavigationLink`:
///
///     Button("Send") { ... }.buttonStyle(.app(.primary))
///     NavigationLink("Settings", value: Screen.settings).buttonStyle(.app(.onDarkOutline))
///
/// Disabled buttons fade automatically.
struct AppButtonStyle: ButtonStyle {
    enum Variant {
        /// Navy fill, white text. The main action on a light screen.
        case primary
        /// Navy outline. A secondary action on a light screen.
        case outline
        /// White fill. The main action on a dark screen.
        case onDark
        /// White outline. A secondary action on a dark screen.
        case onDarkOutline
    }

    let variant: Variant

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(textColour)
            .background(fill, in: shape)
            .overlay {
                if let stroke {
                    shape.stroke(stroke, lineWidth: 1.5)
                }
            }
            .contentShape(shape)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(opacity(isPressed: configuration.isPressed))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 16)
    }

    private var fill: Color {
        switch variant {
        case .primary: Theme.ink
        case .onDark: Color.white
        case .outline, .onDarkOutline: Color.clear
        }
    }

    private var stroke: Color? {
        switch variant {
        case .outline: Theme.ink
        case .onDarkOutline: Color.white.opacity(0.8)
        case .primary, .onDark: nil
        }
    }

    private var textColour: Color {
        switch variant {
        case .primary, .onDarkOutline: Color.white
        case .outline, .onDark: Theme.ink
        }
    }

    private func opacity(isPressed: Bool) -> Double {
        guard isEnabled else { return 0.4 }
        return isPressed ? 0.85 : 1
    }
}

extension ButtonStyle where Self == AppButtonStyle {
    static func app(_ variant: AppButtonStyle.Variant) -> AppButtonStyle {
        AppButtonStyle(variant: variant)
    }
}
