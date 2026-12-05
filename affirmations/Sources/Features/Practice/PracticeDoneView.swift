import SwiftUI

/// The end of a sitting: what was read, the streak, and the goals the person wrote for themselves.
struct PracticeDoneView: View {
    let count: Int
    let streak: Int
    let goals: String
    let onDone: () -> Void

    private var trimmedGoals: String { goals.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            BreathingArt(name: "art-stem", height: Theme.Size.heroArt)
            StepHeading(
                title: "Practice complete",
                subtitle: streak > 1 ? "\(count) lines read. \(streak) days in a row." : "\(count) lines read. That is today done."
            )
            if !trimmedGoals.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Remember why")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                    Text(trimmedGoals)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            Spacer()
            PrimaryButton(title: "Done", action: onDone)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Backdrop())
    }
}
