@preconcurrency import AVFoundation

/// What the camera tab can do right now. `unavailable` covers devices with no camera (the
/// simulator); `denied` also covers a restricted device. Both fall back to picking a photo.
enum CameraAccess: String, CaseIterable, Identifiable {
    case unavailable, notAsked, denied, granted

    var id: String { rawValue }

    /// Shown in the debug picker.
    var title: String {
        switch self {
        case .unavailable: "No camera"
        case .notAsked: "Not asked"
        case .denied: "Denied"
        case .granted: "Allowed"
        }
    }

    /// In debug builds Settings › Development can force a state, so every screen state can be
    /// checked on a simulator, which has no camera.
    static let debugKey = "debug.cameraAccess"

    /// Reads the device and the permission without prompting.
    static var current: CameraAccess {
        if let forced { return forced }
        guard camera(.back) != nil || camera(.front) != nil else { return .unavailable }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return .granted
        case .notDetermined: return .notAsked
        default: return .denied
        }
    }

    /// Shows the system prompt when it has not been answered yet.
    static func request() async -> CameraAccess {
        if let forced { return forced == .notAsked ? .denied : forced }
        guard camera(.back) != nil || camera(.front) != nil else { return .unavailable }
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            _ = await AVCaptureDevice.requestAccess(for: .video)
        }
        return current
    }

    nonisolated static func camera(_ position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }

    private static var forced: CameraAccess? {
        #if DEBUG
        UserDefaults.standard.string(forKey: debugKey).flatMap(CameraAccess.init)
        #else
        nil
        #endif
    }
}
