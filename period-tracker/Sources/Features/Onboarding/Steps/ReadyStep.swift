import SwiftUI

/// "Your personal cycle plan is ready", the three things it gives, a dotted rule, then "More you
/// can get:" with a centred pastel card for each feature the app has.
struct ReadyStep: View {
    let onNext: () -> Void

    private let features: [(title: String, text: String, pose: MascotPose, tint: Color)] = [
        ("Symptom insights", "See which symptoms come back in each phase of your cycle.", .think, Theme.violetSoft),
        ("Gentle routines", "Guided poses for cramps, PMS and sleep, a few minutes each.", .yoga, Theme.accentSoft),
        ("A report for your doctor", "Your cycle history and averages, ready to share.", .read, Theme.Phase.fertileSoft),
        ("Reminders", "Before your period, at the fertile window, or a daily nudge to log.", .bell, Theme.violetSoft),
        ("Themes and Posy", "Pick a home backdrop and the Posy who keeps you company.", .heart, Theme.accentSoft),
    ]

    var body: some View {
        StepScaffold(primaryTitle: "Next", onPrimary: onNext) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Mascot(pose: .gift, size: Theme.Size.stepArt)
                    .frame(maxWidth: .infinity)
                Text("Great, your personal cycle plan is ready")
                    .font(Theme.Typeface.stepTitle)
                    .foregroundStyle(Theme.ink)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(["Period and ovulation predictions", "Daily insights and PMS relief", "Cycle analysis for your health"], id: \.self) { line in
                        Label(line, systemImage: "checkmark")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .labelStyle(CheckLabelStyle())
                    }
                }
                Line()
                    .stroke(Theme.hairline, style: StrokeStyle(lineWidth: Theme.Stroke.selected, lineCap: .round, dash: [2, 6]))
                    .frame(height: Theme.Stroke.selected)
                    .padding(.vertical, Theme.Spacing.xs)
                Text("More you can get:")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity)
                ForEach(features, id: \.title) { feature in
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(feature.title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        Text(feature.text)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        Mascot(pose: feature.pose, size: Theme.Size.cardFeatureArt)
                            .padding(.top, Theme.Spacing.xs)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.xs)
                    .card(fill: feature.tint)
                }
            }
        }
    }
}
