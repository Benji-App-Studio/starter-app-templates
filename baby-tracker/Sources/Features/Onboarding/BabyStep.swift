import SwiftUI

/// The name and birthday of each baby, with a way to add a twin.
struct BabyStep: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            ForEach(draft.babies) { baby in
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    if draft.babies.count > 1 {
                        HStack {
                            Text(baby.trimmedName.isEmpty ? BabyFormState.unnamed : baby.trimmedName)
                                .font(Theme.Typeface.cardTitle)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            Spacer()
                            Button("Remove", role: .destructive) { draft.babies.removeAll { $0.id == baby.id } }
                                .font(Theme.Typeface.callout.weight(.medium))
                                .foregroundStyle(Theme.destructive)
                                .frame(minHeight: Theme.Size.minTap)
                        }
                        .padding(.horizontal, Theme.Spacing.xxs)
                    }
                    BabyFormFields(form: $draft.babies[id: baby.id, fallback: baby], showsArrival: false)
                }
                .transition(Unfold())
            }
            Button { draft.addBaby() } label: {
                Label("Add another baby", systemImage: "plus")
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .animation(Motion.card, value: draft.babies.count)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.babies.count)
    }
}
