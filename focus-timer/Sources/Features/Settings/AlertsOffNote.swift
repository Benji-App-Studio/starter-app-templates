import SwiftUI

/// Under the alerts switch while notifications are off in iOS Settings: why the switch will not
/// stay on, and the way to fix it.
struct AlertsOffNote: View {
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(AlertsConfig.settingsNote)
                .foregroundStyle(Theme.secondary)
            TextAction(
                title: AlertsConfig.openSettings,
                font: Theme.Typeface.caption.weight(.semibold),
                action: onOpenSettings
            )
        }
        .font(Theme.Typeface.caption)
    }
}
