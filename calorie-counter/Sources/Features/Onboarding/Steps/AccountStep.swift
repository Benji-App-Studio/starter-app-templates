import SwiftUI

/// "Create your profile". BiteCount has no server, so this saves an optional email for the profile
/// on this device only: no password, no third-party sign-in. Skip is always available.
struct AccountStep: View {
    let context: QuizContext
    @State private var email = ""
    @FocusState private var focused: Bool

    private var isValid: Bool {
        let value = email.trimmingCharacters(in: .whitespaces)
        return value.contains("@") && value.contains(".") && value.count > 5
    }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            Text("Save your profile")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
            Art("spot-cactus", height: 140)
                .frame(maxWidth: .infinity)
            Text("Add an email to your profile so we can reach you about your subscription. It stays on this device.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            TextField("Email (optional)", text: $email)
                .font(Theme.Typeface.lead)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focused)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.option)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
            Text("We won't send you anything without your permission.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
        } bar: {
            VStack(spacing: Theme.Spacing.xs) {
                BottomActionBar(title: "Save profile", isEnabled: isValid, onBack: context.back) {
                    context.answers.wrappedValue["email"] = email.trimmingCharacters(in: .whitespaces)
                    context.next()
                }
                Button("Skip for now", action: context.next)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: Theme.Size.target)
            }
        }
        .onAppear { email = context.values["email"] ?? "" }
    }
}
