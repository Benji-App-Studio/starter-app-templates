import SwiftUI

/// The first page: the promise in one serif line, and a few lines of a real ledger under it
/// showing what the daily number is.
struct WelcomeBlock: View {
    let step: OnboardingStep
    let currency: String

    private static let example: [(String, Int)] = [
        ("Coffee", 475),
        ("Lunch with Sam", 2340),
        ("Metro card", 3300),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            StepTitle(title: step.title, detail: step.body, font: Theme.Typeface.display)

            VStack(spacing: 0) {
                ForEach(Self.example, id: \.0) { line in
                    LeaderRow(label: line.0) {
                        Text(Money.format(line.1, currency: currency))
                            .font(Theme.Typeface.money)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                    Rule()
                }
                LeaderRow(label: "Left today", labelStyle: Theme.ink) {
                    Text(Money.format(9166, currency: currency))
                        .font(Theme.Typeface.money)
                        .foregroundStyle(Theme.accent)
                        .monospacedDigit()
                }
                .padding(.vertical, Theme.Spacing.sm)
                Rule(double: true)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Example ledger")
        }
    }
}
