import SwiftUI

/// Under the reminder switches while notifications are off in iOS Settings: why nothing will
/// arrive, and the way to fix it.
struct NotificationsOffNote: View {
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(NotificationsConfig.settingsNote)
                .foregroundStyle(Theme.muted)
            Button(NotificationsConfig.openSettings, action: onOpenSettings)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .font(Theme.Typeface.caption)
    }
}
