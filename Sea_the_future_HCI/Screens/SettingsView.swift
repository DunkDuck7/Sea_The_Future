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
                Toggle("Vibrate near the edge", isOn: $app.vibrate)
                Toggle("Blur faces in photos", isOn: $app.blurFaces)
                HStack {
                    Text("Data sources")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Theme.mid)
                }
            }

            // Not part of the design being tested: lets the prototype show a drawn cliff
            // when testing away from the coast, or the real camera to show it could work.
            Section {
                Toggle("Use real camera", isOn: $app.useCamera)
            } header: {
                Text("Prototype only")
            } footer: {
                Text("This prototype shows a drawn cliff so it can be tested away from the coast. Turn this on to use your phone's camera instead (a real iPhone only; the Simulator shows black), then drag, pinch or twist on the live view to fit the lines to the real edge.")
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
