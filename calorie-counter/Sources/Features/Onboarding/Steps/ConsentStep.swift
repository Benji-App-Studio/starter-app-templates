import SwiftUI

/// "Your privacy matters": what happens to the answers, links to the terms, one checkbox.
struct ConsentStep: View {
    let context: QuizContext
    @State private var accepted = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            Text("Your privacy matters")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
            Art("berry-heart", height: 150)
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                TickLine(text: "Your answers stay on this device and only shape your plan", systemImage: "lock.circle.fill")
                TickLine(text: "We don't sell or share your personal data", systemImage: "hand.raised.circle.fill")
                TickLine(text: "Delete everything any time from Settings", systemImage: "trash.circle.fill")
            }
            HStack(spacing: Theme.Spacing.xs) {
                Button("Terms of use") { openURL(AppConfig.termsURL) }
                Text("·").accessibilityHidden(true)
                Button("Privacy policy") { openURL(AppConfig.privacyURL) }
            }
            .font(Theme.Typeface.callout)
            .underline()
            .foregroundStyle(Theme.muted)
            .frame(maxWidth: .infinity)
            Button { accepted.toggle() } label: {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Checkbox(isOn: accepted)
                    Text("I have read and accept the terms of use and the privacy policy")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.body)
                        .multilineTextAlignment(.leading)
                }
                .frame(minHeight: Theme.Size.target)
            }
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(accepted ? .isSelected : [])
        } bar: {
            BottomActionBar(title: "Accept", isEnabled: accepted, onBack: context.back) {
                context.answers.wrappedValue["consent"] = "yes"
                context.next()
            }
        }
        .onAppear { accepted = context.values["consent"] == "yes" }
    }
}
