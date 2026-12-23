import SwiftUI

/// Settings on the left, today's date in the middle, reminders on the right.
struct TodayTopBar: View {
    let onSettings: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack {
            iconButton("gearshape", label: "Settings")
            Spacer()
            Text(Date.now.formatted(.dateTime.month(.abbreviated).day()))
                .font(Theme.Typeface.headline)
                .foregroundStyle(model.homeTheme.ink)
            Spacer()
            iconButton(model.periodReminder || model.dailyLogReminder ? "bell.badge" : "bell", label: "Reminders")
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private func iconButton(_ symbol: String, label: String) -> some View {
        Button(action: onSettings) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(model.homeTheme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
