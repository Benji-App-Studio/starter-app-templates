import SwiftUI

/// How bad it is, 0 to 10: one tall colour ramp on the left, worst at the top, and a drawn face on
/// the right that follows the pick. Colour always sits next to the number and a word.
struct PainStep: View {
    @Bindable var draft: LogDraft

    var body: some View {
        StepPage(question: "How bad is the pain?", hint: "At its worst. You can change it later.") {
            HStack(alignment: .top, spacing: Theme.Spacing.lg) {
                VStack(spacing: 0) {
                    ForEach((0...10).reversed(), id: \.self) { level in
                        PainRow(level: level, isSelected: draft.pain == level) {
                            draft.pain = draft.pain == level ? nil : level
                        }
                    }
                }
                .background(Theme.surface)
                .clipShape(.rect(cornerRadius: Theme.Radius.row))
                .frame(maxWidth: .infinity)
                VStack(spacing: Theme.Spacing.sm) {
                    PainFace(level: Double(draft.pain ?? 0), isSet: draft.pain != nil)
                        .frame(width: Theme.Size.face, height: Theme.Size.face)
                    Text(draft.pain.map(String.init) ?? "–")
                        .font(Theme.Typeface.painNumber.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text(draft.pain.map(PainWords.label) ?? "Tap a number")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                .frame(width: Theme.Size.face)
                .padding(.top, Theme.Spacing.xl)
                .accessibilityElement(children: .combine)
            }
        }
        .motion(Motion.value, value: draft.pain)
        .sensoryFeedback(.selection, trigger: draft.pain)
    }
}
