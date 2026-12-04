import SwiftUI

/// Before the quit day: a countdown to the chosen date, or a button to choose one.
struct QuitDayCard: View {
    @Environment(Router.self) private var router
    let timeUntilQuit: TimeInterval?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label("Your quit day", systemImage: "calendar")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.secondary)
            if let timeUntilQuit {
                Text(countdown(timeUntilQuit))
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                QuietButton(title: "Change my quit date", action: openDate)
            } else {
                Text("Pick a day when you're ready. Your counter starts then.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                PrimaryButton(title: "Set my quit date", action: openDate)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func countdown(_ interval: TimeInterval) -> String {
        let total = Int(interval)
        let days = total / 86_400
        let hours = total % 86_400 / 3_600
        let minutes = total % 3_600 / 60
        return days > 0 ? "In \(days) d \(hours) h" : "In \(hours) h \(minutes) min"
    }

    private func openDate() {
        router.open(.quitDate)
    }
}
