import SwiftUI

struct BabyStep: View {
    @Bindable var draft: OnboardingDraft
    let next: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        QuestionLayout(title: "Tell us about your baby",
                       subtitle: draft.isBorn == false
                           ? "A nickname is fine for now. You can always update this later."
                           : "You can always update this later.") {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ForEach(draft.babies) { baby in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        if draft.babies.count > 1 {
                            HStack {
                                Text(baby.trimmedName.isEmpty ? "Baby" : baby.trimmedName)
                                    .font(Theme.Typeface.cardTitle)
                                    .foregroundStyle(Theme.ink)
                                    .accessibilityAddTraits(.isHeader)
                                Spacer()
                                Button(role: .destructive) {
                                    draft.babies.removeAll { $0.id == baby.id }
                                } label: {
                                    Label("Remove", systemImage: "minus.circle")
                                        .labelStyle(.iconOnly)
                                        .font(.title3)
                                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                                        .contentShape(.rect)
                                }
                            }
                        }
                        BabyFormFields(form: $draft.babies[id: baby.id, fallback: baby], showsArrival: false)
                    }
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                }
            }
            Button { draft.addBaby() } label: {
                Text("More than one? \(Text("Add Another Baby").fontWeight(.medium).foregroundStyle(Theme.accent))")
                    .foregroundStyle(Theme.ink)
                    .font(Theme.Typeface.callout)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add another baby")
            .padding(.top, Theme.Spacing.xl)
            NextButton(isEnabled: draft.babiesValid, action: next)
        }
        .animation(Motion.card, value: draft.babies.count)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.babies.count)
    }
}
