import SwiftUI

/// "Your personal cycle plan is ready", the three things it gives, then "More you can get:" with a
/// card for each feature the app has.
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
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(["Period and ovulation predictions", "Daily insights and PMS relief", "Cycle analysis for your health"], id: \.self) { line in
                        Label(line, systemImage: "checkmark")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .labelStyle(CheckLabelStyle())
                    }
                }
                Divider().overlay(Theme.hairline)
                Text("More you can get:")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity)
                ForEach(features, id: \.title) { feature in
                    HStack(spacing: Theme.Spacing.md) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(feature.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(feature.text)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                        Mascot(pose: feature.pose, size: Theme.Size.smallArt)
                    }
                    .card(fill: feature.tint)
                }
            }
        }
    }
}
