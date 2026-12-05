import SwiftUI

/// "Don't miss your task!": the app's own ask before the system prompt, with a preview of what
/// an alert looks like. Allow shows the system prompt; Skip For Now leaves it for later.
struct NotificationPrompt: View {
    var taskTitle = "Go for a walk"
    var onFinish: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @State private var asking = false
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            preview
                .padding(Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
        }
        .safeAreaInset(edge: .bottom) { actions }
        .background(Theme.background)
        .accessibilityAddTraits(.isModal)
        .presentationDetents([.large])
        .interactiveDismissDisabled(asking)
        .onAppear {
            withAnimation(Motion.screen.delay(0.25)) { shown = true }
        }
    }

    private var preview: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(decorative: "lumi-wake")
                .resizable()
                .scaledToFit()
                .frame(height: 130)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                HighlightTitle(before: "Don't miss your ", highlight: "task", after: "!", font: Theme.Typeface.title2)
                    .multilineTextAlignment(.center)
                Text("Stay on track with gentle alerts when your tasks start and end.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: Theme.Spacing.sm) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [Theme.nightBottom, Theme.nightTop], startPoint: .top, endPoint: .bottom))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().fill(TaskColor.apricot.color).frame(width: 14, height: 14))
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(taskTitle).font(Theme.Typeface.subheadline.weight(.semibold))
                        Spacer()
                        Text("now").font(Theme.Typeface.micro).foregroundStyle(Theme.muted)
                    }
                    Text("Starting now. You've got this.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.sm)
            .background(.regularMaterial, in: .rect(cornerRadius: Theme.Radius.card))
            .offset(y: shown || reduceMotion ? 0 : -16)
            .opacity(shown ? 1 : 0)
            .accessibilityHidden(true)
        }
    }

    private var actions: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: "Allow Notifications", isWorking: asking) {
                Task {
                    asking = true
                    _ = await Reminders.requestPermission()
                    asking = false
                    finish()
                }
            }
            Button(action: finish) {
                Text("Skip For Now")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private func finish() {
        onFinish()
        dismiss()
    }
}
