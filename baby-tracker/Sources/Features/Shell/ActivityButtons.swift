import SwiftUI

/// Activity's buttons in the header: the day's summary and the reminders.
struct ActivityButtons: View {
    @Environment(Navigator.self) private var navigator

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Button { navigator.sheet = .summary } label: { HeaderButton(symbol: "list.bullet.clipboard") }
                .accessibilityLabel("Summary")
            Button { navigator.path.append(.reminders) } label: { HeaderButton(symbol: "bell") }
                .accessibilityLabel("Reminders")
        }
        .buttonStyle(PressStyle())
    }
}
