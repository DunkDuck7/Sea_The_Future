import SwiftUI

/// S2: three safety promises the user must tick before the live view opens.
struct SafetyView: View {
    private static let promises = [
        "I'm at least 5 m from the edge",
        "I'll look where I'm walking",
        "I won't lean over for a better view"
    ]

    @State private var ticked: Set<Int> = []

    private var allTicked: Bool {
        ticked.count == Self.promises.count
    }

    var body: some View {
        Page {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34))
                .foregroundStyle(Theme.coral)
                .accessibilityHidden(true)
            Text("Before you start")
                .font(Theme.display(30))
            Text("Cliff edges crumble without warning. Stay at least 5 m back.")
                .foregroundStyle(Theme.mid)

            checklist

            // Shown in full rather than behind a tap, because the low-fi participant missed the link.
            VStack(alignment: .leading, spacing: 4) {
                Text("Why am I seeing this?")
                    .font(.subheadline.bold())
                Text("The edge is often closer than it looks on screen, so we ask every time.")
                    .foregroundStyle(Theme.mid)
            }

            NavigationLink("Start AR View", value: Screen.live)
                .buttonStyle(.app(.primary))
                .disabled(!allTicked)
        }
        .navigationTitle("Safety")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var checklist: some View {
        VStack(spacing: 0) {
            ForEach(Self.promises.indices, id: \.self) { index in
                ChecklistRow(text: Self.promises[index], isOn: isTicked(index))
                if index < Self.promises.count - 1 {
                    Divider()
                }
            }
        }
        .card()
    }

    private func isTicked(_ index: Int) -> Binding<Bool> {
        Binding(
            get: { ticked.contains(index) },
            set: { isOn in
                if isOn {
                    ticked.insert(index)
                } else {
                    ticked.remove(index)
                }
            }
        )
    }
}

/// One tickable promise.
private struct ChecklistRow: View {
    let text: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isOn ? Theme.teal : Theme.mid)
                Text(text)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .frame(minHeight: 52)
            .foregroundStyle(Theme.ink)
        }
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview("S2 Safety") {
    AppPreview(path: [.safety])
}
