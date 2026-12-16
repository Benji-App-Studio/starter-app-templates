import SwiftUI

/// After a session: the breath count inside Ebbly's bloom, a short line, the streak and total sessions.
struct SessionSummary: View {
    let breaths: Int
    let minutes: Int
    let streak: Int
    let total: Int
    let done: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ScrollView {
                content
                    .padding(.vertical, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.center)
            PrimaryButton(title: "Continue", look: .dusk, action: done)
        }
        .foregroundStyle(Theme.Dusk.ink)
        .padding(Theme.Spacing.gutter)
        .onAppear {
            withAnimation(Motion.gated(Motion.draw, reduceMotion: reduceMotion)) { shown = true }
        }
        .sensoryFeedback(.success, trigger: shown) { _, new in new }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.lg) {
                Wordmark()
                    .accessibilityHidden(true)
                BreathBloom(size: 236) {
                    VStack(spacing: 0) {
                        Text("\(shown ? breaths : 0)")
                            .font(.system(size: 64, weight: .semibold, design: .rounded).monospacedDigit())
                            .contentTransition(.numericText(value: Double(shown ? breaths : 0)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(breaths == 1 ? "Breath" : "Breaths")
                            .font(Theme.Typeface.headline)
                            .opacity(0.8)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            Text(line)
                .font(Theme.Typeface.emphasisSmall)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 0) {
                tile("Streak", value: streak, unit: streak == 1 ? "day" : "days")
                Rectangle().fill(Theme.Dusk.cardStroke).frame(width: 1)
                tile("Sessions", value: total, unit: "in total")
            }
            .fixedSize(horizontal: false, vertical: true)
            .background(Theme.Dusk.glass, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.Dusk.cardStroke, lineWidth: 1)
            }
        }
    }

    private var line: String {
        if streak > 1 { return "\(minutes) calm \(minutes == 1 ? "minute" : "minutes"). That is \(streak) days in a row." }
        return "\(minutes) calm \(minutes == 1 ? "minute" : "minutes"). A good start to the habit."
    }

    private func tile(_ title: String, value: Int, unit: String) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(Theme.Typeface.label)
                .opacity(0.75)
            Text("\(value)")
                .font(Theme.Typeface.display.monospacedDigit())
            Text(unit)
                .font(Theme.Typeface.caption)
                .opacity(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .accessibilityElement(children: .combine)
    }
}
