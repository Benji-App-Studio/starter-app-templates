import SwiftUI

/// Shown instead of the live picture: no camera on this device, access not yet asked, access
/// turned off, or the camera failed to start. Each says what happened and gives a way forward.
struct CameraStateCard: View {
    let access: CameraAccess
    let failure: String?
    let onChoosePhoto: () -> Void
    let onOpenSettings: () -> Void
    let onAllow: () -> Void
    let onRetry: () -> Void
    /// Shown as a quiet text button under the others, e.g. "Skip for now" in onboarding.
    var skipTitle: String?
    var onSkip: () -> Void = {}

    private var symbol: String {
        if failure != nil { return "exclamationmark.triangle" }
        return access == .denied ? "video.slash" : "camera"
    }

    private var title: String {
        if failure != nil { return "The camera could not start" }
        switch access {
        case .unavailable: return "No front camera here"
        case .denied: return "Camera access is off"
        case .notAsked, .granted: return "Allow the camera"
        }
    }

    private var message: String {
        if let failure { return "\(failure) You can choose a photo from your library instead." }
        switch access {
        case .unavailable: return "This device has no front camera, so a live photo is not possible. Choose a photo from your library instead."
        case .denied: return "Turn the camera on for \(AppConfig.name) in Settings, or choose a photo from your library. Photos stay on this phone."
        case .notAsked, .granted: return "\(AppConfig.name) uses the front camera only when you take a progress photo. Photos stay on this phone."
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.smallArt, height: Theme.Size.smallArt)
                .background(Theme.surface, in: .circle)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            VStack(spacing: Theme.Spacing.xs) {
                if failure != nil {
                    PrimaryButton(title: "Try again", action: onRetry)
                } else if access == .denied {
                    PrimaryButton(title: "Open Settings", action: onOpenSettings)
                } else if access == .notAsked {
                    PrimaryButton(title: "Allow camera", action: onAllow)
                }
                PrimaryButton(title: "Choose a photo", fill: Theme.surface, ink: Theme.accent, action: onChoosePhoto)
                if let skipTitle {
                    LinkButton(title: skipTitle, action: onSkip)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}
