import SwiftUI

struct BabyStep: View {
    @Bindable var draft: OnboardingDraft
    let next: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        QuestionLayout(title: "Tell us about your baby",
                       subtitle: draft.isBorn == false ? "Add a name you love, even if it's a nickname for now." : nil,
                       isEnabled: draft.babiesValid, action: next) {
            ForEach(draft.babies) { baby in
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    if draft.babies.count > 1 {
                        HStack {
                            SectionLabel(text: baby.trimmedName.isEmpty ? "Baby" : baby.trimmedName)
                            Button("Remove", systemImage: "minus.circle", role: .destructive) {
                                draft.babies.removeAll { $0.id == baby.id }
                            }
                            .labelStyle(.iconOnly)
                            .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        }
                    }
                    BabyFormFields(form: $draft.babies[id: baby.id, fallback: baby], showsArrival: false)
                }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
            Button("Add Another Baby", systemImage: "plus.circle") { draft.addBaby() }
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.minTap)
        }
        .animation(Motion.card, value: draft.babies.count)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.babies.count)
    }
}
