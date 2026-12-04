import SwiftUI
import UIKit
import AVFoundation

/// Owns the one shared camera session. Camera views call `acquire()` when they appear
/// and `release()` when they go away; the session runs while anyone is using it.
final class CameraController {
    static let shared = CameraController()

    let session = AVCaptureSession()
    private var userCount = 0
    private var isConfigured = false

    private init() {}

    func acquire() {
        userCount += 1
        guard userCount == 1 else { return }
        Task {
            guard await AVCaptureDevice.requestAccess(for: .video) else { return }
            self.startIfNeeded()
        }
    }

    func release() {
        userCount = max(0, userCount - 1)
        guard userCount == 0 else { return }
        DispatchQueue.global(qos: .userInitiated).async { [session] in
            session.stopRunning()
        }
    }

    private func startIfNeeded() {
        guard userCount > 0 else { return }
        if !isConfigured { configure() }
        DispatchQueue.global(qos: .userInitiated).async { [session] in
            if !session.isRunning { session.startRunning() }
        }
    }

    /// Connects the back camera. Does nothing where there is no camera (the Simulator).
    private func configure() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        session.beginConfiguration()
        if session.canAddInput(input) { session.addInput(input) }
        session.commitConfiguration()
        isConfigured = true
    }
}

/// UIKit view that shows the camera session and starts or stops it as it joins or
/// leaves the screen.
final class CameraPreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    private var isUsingCamera = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        guard let previewLayer = layer as? AVCaptureVideoPreviewLayer else { return }
        previewLayer.session = CameraController.shared.session
        previewLayer.videoGravity = .resizeAspectFill
    }

    required init?(coder: NSCoder) {
        fatalError("CameraPreviewView is only created in code.")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil, !isUsingCamera {
            isUsingCamera = true
            CameraController.shared.acquire()
        } else if window == nil, isUsingCamera {
            isUsingCamera = false
            CameraController.shared.release()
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
