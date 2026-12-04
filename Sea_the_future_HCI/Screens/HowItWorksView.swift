import SwiftUI

/// S9: three numbered steps explaining the app.
struct HowItWorksView: View {
    private static let steps = [
        Step(title: "Stand back", detail: "Keep clear of the edge, then open the camera view."),
        Step(title: "Slide through time", detail: "Drag between Past, Present and Future to see how the edge moves."),
        Step(title: "Add a photo", detail: "Send what you see to scientists, then check back to see how it was used.")
    ]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Page {
            ForEach(Array(Self.steps.enumerated()), id: \.element.title) { index, step in
                StepCard(number: index + 1, step: step)
            }
            Text("Future predictions are best guesses, not promises. Tap How sure? to see the range.")
                .font(.footnote)
                .foregroundStyle(Theme.mid)
            Button("Got it") { dismiss() }
                .buttonStyle(.app(.primary))
        }
        .navigationTitle("How it works?")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Step {
    let title: String
    let detail: String
}

private struct StepCard: View {
    let number: Int
    let step: Step

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Theme.teal))
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.headline)
                Text(step.detail)
                    .foregroundStyle(Theme.mid)
            }
        }
        .card()
    }
}

#Preview("S9 How it works") {
    AppPreview(path: [.howItWorks])
}
