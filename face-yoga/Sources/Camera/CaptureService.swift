@preconcurrency import AVFoundation

/// The front-camera session. An actor, so configuring, starting and stopping never block the main
/// thread. The screen holds one, shows `session` in `CameraPreview` and asks for a JPEG.
actor CaptureService {
    /// Read by the preview layer on the main thread; AVFoundation allows that.
    nonisolated let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var isConfigured = false
    private var delegate: PhotoCaptureDelegate?
    private static let portraitAngle: CGFloat = 90

    /// Adds the front camera and the photo output once, then starts the session.
    func start() throws {
        if !isConfigured {
            guard let camera = CameraAccess.frontCamera else { throw CaptureError.noCamera }
            let input = try AVCaptureDeviceInput(device: camera)
            session.beginConfiguration()
            defer { session.commitConfiguration() }
            session.sessionPreset = .photo
            guard session.canAddInput(input), session.canAddOutput(output) else { throw CaptureError.noCamera }
            session.addInput(input)
            session.addOutput(output)
            // Save what the mirror-like preview shows, so a selfie reads the way it was framed.
            if let connection = output.connection(with: .video), connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = true
            }
            // The app is portrait only: 90 degrees keeps the saved photo upright (written as Exif).
            if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(Self.portraitAngle) {
                connection.videoRotationAngle = Self.portraitAngle
            }
            isConfigured = true
        }
        if !session.isRunning { session.startRunning() }
    }

    func stop() {
        if session.isRunning { session.stopRunning() }
    }

    /// One still as JPEG data.
    func capture() async throws -> Data {
        guard isConfigured, session.isRunning else { throw CaptureError.notRunning }
        let data: Data = try await withCheckedThrowingContinuation { continuation in
            let delegate = PhotoCaptureDelegate(continuation: continuation)
            self.delegate = delegate
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            output.capturePhoto(with: settings, delegate: delegate)
        }
        delegate = nil
        return data
    }
}
