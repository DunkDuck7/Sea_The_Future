import SwiftUI

/// S5: take today's photo, lined up with an earlier one, and add the conditions.
struct AddPhotoView: View {
    @EnvironmentObject private var app: AppState

    @State private var tide: Tide = .low
    @State private var waves: Waves = .calm
    @State private var note = ""

    var body: some View {
        Page {
            viewfinder

            Text("Tide")
                .font(.subheadline.bold())
            Picker("Tide", selection: $tide) {
                ForEach(Tide.allCases) { tide in
                    Text(tide.rawValue).tag(tide)
                }
            }
            .pickerStyle(.segmented)

            Text("Waves")
                .font(.subheadline.bold())
            Picker("Waves", selection: $waves) {
                ForEach(Waves.allCases) { waves in
                    Text(waves.rawValue).tag(waves)
                }
            }
            .pickerStyle(.segmented)

            Text("Anything new? (optional)")
                .font(.subheadline.bold())
            TextField("e.g. a fresh rockfall", text: $note)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14))

            Button("Send to scientists") {
                app.submitPhoto(tide: tide, waves: waves, note: note)
            }
            .buttonStyle(.app(.primary))
        }
        .navigationTitle("Add today's photo")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Camera view with a faint dashed outline of the earlier photo to line up with.
    private var viewfinder: some View {
        ZStack {
            LiveBackdrop()
            Path { path in
                path.move(to: CGPoint(x: 0, y: 130))
                path.addLine(to: CGPoint(x: 420, y: 110))
            }
            .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 2.5, dash: [8, 6]))
            VStack {
                Text("Line up with the old photo")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.regularMaterial, in: Capsule())
                Spacer()
                Circle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: 54, height: 54)
            }
            .padding(10)
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview("S5 Log photo") {
    AppPreview(path: [.safety, .live, .addPhoto])
}
