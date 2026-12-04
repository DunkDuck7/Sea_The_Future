import SwiftUI

/// S10: units, text size, camera and privacy settings.
struct SettingsView: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        Form {
            Section("Units") {
                Picker("Units", selection: $app.units) {
                    ForEach(DistanceUnit.allCases) { unit in
                        Text(unit.rawValue).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Text size") {
                Picker("Text size", selection: $app.textSize) {
                    ForEach(TextSize.allCases) { size in
                        Text(size.label).tag(size)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                Toggle("Use the camera", isOn: $app.useCamera)
                Toggle("Vibrate near the edge", isOn: $app.vibrate)
                Toggle("Blur faces in photos", isOn: $app.blurFaces)
                HStack {
                    Text("Data sources")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Theme.mid)
                }
            } footer: {
                Text("With the camera on, the lines sit over what your phone sees. Drag up or down on the live view to line them up with the horizon.")
            }
        }
        .tint(Theme.teal)
        .scrollContentBackground(.hidden)
        .background(Theme.foam.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("S10 Settings") {
    AppPreview(path: [.settings])
}
