import SwiftUI

/// Step 11: a local profile. Rally has no account, so this replaces the reference's sign-up,
/// email check and profile screens with one name field that stays on the phone.
struct NameStep: View {
    let onSubmit: () -> Void
    @Environment(AppModel.self) private var model
    @FocusState private var focused: Bool

    var body: some View {
        @Bindable var model = model
        StepScroll(title: "What should \(model.partner.name) call you?",
                   caption: "Used for your greeting and reminders. It never leaves your phone.") {
            TextField("First name", text: $model.name)
                .font(Theme.Typeface.title)
                .multilineTextAlignment(.center)
                .textContentType(.givenName)
                .submitLabel(.continue)
                .focused($focused)
                .onSubmit(onSubmit)
                .padding(Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionHeight)
                .background(Theme.grouped, in: .rect(cornerRadius: Theme.Radius.group))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.group)
                        .strokeBorder(focused ? Theme.accent : Theme.hairline, lineWidth: focused ? Theme.Stroke.selected : 1)
                }
                .animation(Motion.quick, value: focused)
        }
        .onAppear { focused = true }
    }
}
