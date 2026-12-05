import SwiftUI

struct AboutYouStep: View {
    @Bindable var draft: OnboardingDraft
    @Environment(AppModel.self) private var model
    let next: () -> Void

    var body: some View {
        @Bindable var model = model
        QuestionLayout(title: "A little about you",
                       subtitle: "Your name shows on your own profile. Nothing leaves this iPhone.",
                       isEnabled: !model.parentName.trimmingCharacters(in: .whitespaces).isEmpty,
                       action: next) {
            FormGroup {
                FormRow(label: "First name") {
                    TextField("Your name", text: $model.parentName)
                        .multilineTextAlignment(.trailing)
                        .textContentType(.givenName)
                        .submitLabel(.done)
                }
                Button {
                    draft.showsRelationship = true
                } label: {
                    FormRow(label: "Relationship to baby") {
                        Text(model.relationship.title).foregroundStyle(Theme.secondary)
                        Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundStyle(Theme.muted)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(isPresented: $draft.showsRelationship) {
            RelationshipSheet(selection: $model.relationship)
        }
    }
}
