import SwiftUI

/// After "Yes" to inviting someone: an invite card and the share sheet. Skip moves on.
struct InviteStep: View {
    let context: QuizContext

    private var message: String {
        "I'm starting my plan with \(AppConfig.name), the friendly calorie counter. Want to do it with me?"
    }

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("You're invited")
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(.white, in: .capsule)
                Spacer(minLength: Theme.Spacing.lg)
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading) {
                        Text(AppConfig.name)
                            .font(.system(.title2, design: .rounded).weight(.heavy))
                        Text("From \(context.values.displayName)")
                            .font(Theme.Typeface.callout)
                    }
                    .foregroundStyle(.white)
                    Spacer()
                    Art("berry-cheer", height: 90)
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: 200, alignment: .topLeading)
            .background(Theme.accent.gradient, in: .rect(cornerRadius: Theme.Radius.card))
            QuizHeading(title: "Send it to a friend or family member")
            Text("They get the same personal quiz. You get a buddy who knows what you're working on.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
        } bar: {
            VStack(spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.sm) {
                    if let back = context.back { BackCircleButton(action: back) }
                    ShareLink(item: message) {
                        Text("Share invite").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .simultaneousGesture(TapGesture().onEnded { context.answers.wrappedValue["inviteSent"] = "yes" })
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                Button("Skip", action: context.next)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: Theme.Size.target)
                    .padding(.horizontal, Theme.Spacing.lg)
            }
        }
        .onChange(of: context.values["inviteSent"]) { _, new in
            if new == "yes" { Task { try? await Task.sleep(for: .seconds(1)); context.next() } }
        }
    }
}
