import SwiftUI

/// The mix the answers built, named over the mesh: what plays and how it ends.
struct TonightHero: View {
    let plan: NightPlan

    private var ending: String {
        plan.timerMinutes.map { "Fades out after \(NightFormat.timer($0))" } ?? "Plays all night"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Tonight")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink.secondary)
            Text(plan.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Label(ending, systemImage: "moon.zzz")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
