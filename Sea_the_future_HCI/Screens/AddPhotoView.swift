import SwiftUI
import UIKit

/// S5: take today's photo, lined up with an earlier one, and add the conditions.
///
/// With the real camera on, the shutter takes a photo, Retake clears it, and
/// "Send to scientists" takes one first if you haven't. With the camera off, the drawn
/// cliff stands in for the camera and the contribution is sent without a photo.
struct AddPhotoView: View {
    @EnvironmentObject private var app: AppState

    @State private var tide: Tide = .low
    @State private var waves: Waves = .calm
    @State private var note = ""
    @State private var photo: UIImage?
    @State private var isTakingPhoto = false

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
                Task { await send() }
            }
            .buttonStyle(.app(.primary))
            .disabled(isTakingPhoto)
        }
        .navigationTitle("Add today's photo")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Parts

    /// Camera view (or the photo just taken) with a faint dashed outline of the earlier
    /// photo to line up with.
    private var viewfinder: some View {
        ZStack {
            ZStack {
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    LiveBackdrop()
                }
                OldPhotoOutline()
            }
            .croppedLikePhoto()

            VStack {
                Text(photo == nil ? "Line up with the old photo" : "Photo taken. Check it lines up.")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.regularMaterial, in: Capsule())
                Spacer()
                if photo == nil {
                    shutter
                } else {
                    retakeButton
                }
            }
            .padding(12)
        }
        .frame(height: 380)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    /// With the real camera on, a working shutter. Otherwise the same drawn ring as before.
    @ViewBuilder
    private var shutter: some View {
        if app.useCamera {
            Button {
                Task { await takePhoto() }
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.white, lineWidth: 4)
                        .frame(width: 64, height: 64)
                    Circle()
                        .fill(Color.white.opacity(isTakingPhoto ? 0.4 : 0.85))
                        .frame(width: 50, height: 50)
                }
            }
            .buttonStyle(.plain)
            .disabled(isTakingPhoto)
            .accessibilityLabel("Take photo")
        } else {
            Circle()
                .stroke(Color.white, lineWidth: 4)
                .frame(width: 54, height: 54)
        }
    }

    /// Shown once a photo is taken: clears it and goes back to the camera.
    private var retakeButton: some View {
        Button {
            photo = nil
        } label: {
            Label("Retake photo", systemImage: "arrow.counterclockwise")
                .font(.subheadline.bold())
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(.regularMaterial, in: Capsule())
                .foregroundStyle(Theme.ink)
        }
        .buttonStyle(.plain)
    }

    // MARK: Actions

    private func takePhoto() async {
        isTakingPhoto = true
        photo = await CameraController.shared.capturePhoto()
        isTakingPhoto = false
    }

    /// Takes a photo first if the camera is on and none has been taken, then sends.
    private func send() async {
        if app.useCamera, photo == nil {
            await takePhoto()
        }
        app.submitPhoto(tide: tide, waves: waves, note: note, photo: photo)
    }
}

/// Faint dashed line along the cliff edge in the earlier photo, to line today's photo up with.
private struct OldPhotoOutline: View {
    var body: some View {
        Canvas { context, size in
            let scale = SceneScale(canvas: size)
            let line = Path(polyline: [scale.point(0, 307), scale.point(296, 262)])
            context.stroke(line, with: .color(.white.opacity(0.9)),
                           style: StrokeStyle(lineWidth: 2.5, dash: [8, 6]))
        }
        .allowsHitTesting(false)
    }
}

#Preview("S5 Log photo") {
    AppPreview(path: [.safety, .live, .addPhoto])
}
