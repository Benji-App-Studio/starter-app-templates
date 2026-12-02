import SwiftUI

/// One quiet line on each question: the mix and timer the answers so far would give tonight.
/// It changes as you pick, together with the mesh, so every answer shows what it does.
struct PlanPreviewLine: View {
    let plan: NightPlan

    private var text: String {
        let ending = plan.timerMinutes.map { "fades out after \(NightFormat.timer($0))" } ?? "plays all night"
        return "\(plan.title), \(ending)"
    }

    var body: some View {
        Label(text, systemImage: "moon.zzz")
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink.secondary)
            .contentTransition(.opacity)
            .animation(Motion.step, value: plan)
            .accessibilityLabel("Tonight: \(text)")
    }
}
