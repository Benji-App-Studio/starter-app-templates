import SwiftUI

struct AboutYouStep: View {
    @Bindable var draft: OnboardingDraft
    @Environment(AppModel.self) private var model
    let next: () -> Void

    var body: some View {
        @Bindable var model = model
        QuestionLayout(title: "A little about you",
                       subtitle: "Your name shows on your own profile. Nothing leaves this iPhone.") {
            VStack(spacing: Theme.Spacing.md) {
                FloatingTextField(label: "Your first name", text: $model.parentName)
                Button {
                    draft.showsRelationship = true
                } label: {
                    FieldBox {
                        HStack(spacing: Theme.Spacing.sm) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Relationship to baby")
                                    .font(.system(.subheadline, design: .serif))
                                    .foregroundStyle(Theme.secondary)
                                Text(model.relationship.title)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                            }
                            Spacer(minLength: Theme.Spacing.xs)
                            Image(systemName: "chevron.down")
                                .font(.callout)
                                .foregroundStyle(Theme.ink)
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Relationship to baby")
                .accessibilityValue(model.relationship.title)
                .accessibilityAddTraits(.isButton)
            }
            NextButton(isEnabled: !model.parentName.trimmingCharacters(in: .whitespaces).isEmpty, action: next)
        }
        .sheet(isPresented: $draft.showsRelationship) {
            RelationshipSheet(selection: $model.relationship)
        }
    }
}
