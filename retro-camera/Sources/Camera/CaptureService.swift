@preconcurrency import AVFoundation

/// The camera session. An actor, so configuring, starting and stopping never block the main thread.
/// The camera screen shows `session` in `CameraPreview` and asks for a JPEG; the film is applied
/// after capture by `FilmEngine`, the same way as for an imported photo.
actor CaptureService {
    /// Read by the preview layer on the main thread; AVFoundation allows that.
    nonisolated let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var input: AVCaptureDeviceInput?
    private var delegate: PhotoCaptureDelegate?
    private static let portraitAngle: CGFloat = 90

    /// Adds the camera and the photo output once, then starts the session.
    func start(position: AVCaptureDevice.Position) throws {
        if input == nil || input?.device.position != position {
            try configure(position: position)
        }
        if !session.isRunning { session.startRunning() }
    }

    func stop() {
        if session.isRunning { session.stopRunning() }
    }

    /// One still as JPEG data, with the flash if asked and available.
    func capture(flash: Bool) async throws -> Data {
        guard input != nil, session.isRunning else { throw CaptureError.notRunning }
        let data: Data = try await withCheckedThrowingContinuation { continuation in
            let delegate = PhotoCaptureDelegate(continuation: continuation)
            self.delegate = delegate
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            if output.supportedFlashModes.contains(.on) {
                settings.flashMode = flash ? .on : .off
            }
            output.capturePhoto(with: settings, delegate: delegate)
        }
        delegate = nil
        return data
    }

    private func configure(position: AVCaptureDevice.Position) throws {
        guard let camera = CameraAccess.camera(position) else { throw CaptureError.noCamera }
        let newInput = try AVCaptureDeviceInput(device: camera)
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo
        if let input { session.removeInput(input) }
        guard session.canAddInput(newInput) else { throw CaptureError.noCamera }
        session.addInput(newInput)
        input = newInput
        if !session.outputs.contains(output) {
            guard session.canAddOutput(output) else { throw CaptureError.noCamera }
            session.addOutput(output)
        }
        if let connection = output.connection(with: .video) {
            // The app is portrait only: 90 degrees keeps the saved photo upright (written as Exif).
            if connection.isVideoRotationAngleSupported(Self.portraitAngle) {
                connection.videoRotationAngle = Self.portraitAngle
            }
            // A selfie is saved the way the mirror-like preview showed it.
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = position == .front
            }
        }
    }
}
