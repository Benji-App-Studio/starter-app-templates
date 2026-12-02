import SwiftUI

/// Under the reminder switch while it is on but iOS blocks notifications: says so, and opens the
/// Settings app.
struct ReminderBlockedLine: View {
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(ReminderConfig.blockedLine, systemImage: "bell.slash")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.destructive)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open Settings", action: onOpenSettings)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
                .buttonStyle(.borderless)
        }
    }
}
