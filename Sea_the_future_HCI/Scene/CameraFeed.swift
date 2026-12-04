import SwiftUI
import UIKit
import AVFoundation

/// Owns the one shared camera session and the camera previews on screen.
///
/// A camera session can only feed one preview at a time, so only the most recently shown
/// preview is connected. When it goes away, the one underneath reconnects. The session
/// keeps running while moving between screens, and only stops a moment after the last
/// preview has gone, so the camera does not flicker or stall during navigation.
final class CameraController {
    static let shared = CameraController()

    let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    /// All session work runs here, in order, off the main thread.
    private let sessionQueue = DispatchQueue(label: "SeaTheFuture.camera")

    /// Previews on screen, oldest first. Only the last one is connected to the session.
    private var previews: [CameraPreviewView] = []
    private var hasAccess = false
    private var isConfigured = false
    private var pendingStop: DispatchWorkItem?

    private init() {}

    // MARK: Previews

    /// Called when a preview joins the screen. It takes over the camera image.
    func attach(_ preview: CameraPreviewView) {
        previews.last?.disconnect()
        previews.removeAll { $0 === preview }
        previews.append(preview)
        preview.connect(to: session)
        cancelPendingStop()
        Task { await startIfAllowed() }
    }

    /// Called when a preview leaves the screen. The preview underneath, if any, takes over.
    func detach(_ preview: CameraPreviewView) {
        let wasConnected = previews.last === preview
        previews.removeAll { $0 === preview }
        preview.disconnect()
        if wasConnected {
            previews.last?.connect(to: session)
        }
        if previews.isEmpty {
            scheduleStop()
        }
    }

    // MARK: Photos

    /// Takes a photo with the back camera. Returns nil if there is no camera, access was
    /// refused, or the capture failed.
    func capturePhoto() async -> UIImage? {
        guard hasAccess, isConfigured else { return nil }
        let output = photoOutput
        return await withCheckedContinuation { continuation in
            let processor = PhotoCaptureProcessor { image in
                continuation.resume(returning: image)
            }
            sessionQueue.async {
                guard output.connection(with: .video) != nil else {
                    processor.finish(with: nil)
                    return
                }
                Self.setPortrait(output.connection(with: .video))
                output.capturePhoto(with: AVCapturePhotoSettings(), delegate: processor)
            }
        }
    }

    // MARK: Session

    private func startIfAllowed() async {
        if !hasAccess {
            hasAccess = await AVCaptureDevice.requestAccess(for: .video)
        }
        guard hasAccess, !previews.isEmpty else { return }

        let session = session
        let output = photoOutput
        if !isConfigured {
            isConfigured = true
            sessionQueue.async {
                Self.configure(session, photoOutput: output)
            }
        }
        sessionQueue.async {
            if !session.isRunning { session.startRunning() }
        }
    }

    /// Stops the session shortly after the last preview leaves, unless another preview
    /// appears first (as it does when moving from the live view to Log photo).
    private func scheduleStop() {
        cancelPendingStop()
        let session = session
        let stop = DispatchWorkItem {
            if session.isRunning { session.stopRunning() }
        }
        pendingStop = stop
        sessionQueue.asyncAfter(deadline: .now() + 1.5, execute: stop)
    }

    private func cancelPendingStop() {
        pendingStop?.cancel()
        pendingStop = nil
    }

    /// Connects the back camera and the photo output. Does nothing without a camera (the Simulator).
    nonisolated private static func configure(_ session: AVCaptureSession, photoOutput: AVCapturePhotoOutput) {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        session.beginConfiguration()
        session.sessionPreset = .photo
        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        session.commitConfiguration()
    }

    /// Photos come out upright when the phone is held in portrait, as the app is designed for.
    nonisolated private static func setPortrait(_ connection: AVCaptureConnection?) {
        guard let connection, connection.isVideoRotationAngleSupported(90) else { return }
        connection.videoRotationAngle = 90
    }
}

/// Receives one photo from the camera and hands it back as a `UIImage`. Keeps itself
/// alive until the photo arrives, because the photo output does not hold on to it.
nonisolated final class PhotoCaptureProcessor: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: @Sendable (UIImage?) -> Void
    private var keepAlive: PhotoCaptureProcessor?

    init(completion: @escaping @Sendable (UIImage?) -> Void) {
        self.completion = completion
        super.init()
        keepAlive = self
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = error == nil ? photo.fileDataRepresentation().flatMap { UIImage(data: $0) } : nil
        finish(with: image)
    }

    func finish(with image: UIImage?) {
        guard keepAlive != nil else { return }
        keepAlive = nil
        completion(image)
    }
}

/// UIKit view that shows the camera image. It tells `CameraController` when it joins or
/// leaves the screen, so the controller can decide which preview gets the camera.
final class CameraPreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    private var previewLayer: AVCaptureVideoPreviewLayer? {
        layer as? AVCaptureVideoPreviewLayer
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        previewLayer?.videoGravity = .resizeAspectFill
    }

    required init?(coder: NSCoder) {
        fatalError("CameraPreviewView is only created in code.")
    }

    func connect(to session: AVCaptureSession) {
        previewLayer?.session = session
    }

    func disconnect() {
        previewLayer?.session = nil
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            CameraController.shared.attach(self)
        } else {
            CameraController.shared.detach(self)
        }
    }
}

/// The live camera image, for use in SwiftUI.
struct CameraFeed: UIViewRepresentable {
    func makeUIView(context: Context) -> CameraPreviewView {
        CameraPreviewView()
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {}
}
