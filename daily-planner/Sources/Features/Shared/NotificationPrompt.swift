import SwiftUI

/// "Don't Miss Your Task!": the app's own ask before the system prompt, as a short sheet over the
/// plan, with a preview of what an alert looks like. Allow shows the system prompt; Skip For Now
/// leaves it for later. It scrolls at large text sizes so the buttons never fall off.
struct NotificationPrompt: View {
    var taskTitle = "Go for a walk"
    var taskTime = "6:00–7:00 AM"
    var onFinish: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var asking = false
    @State private var shown = false

    var body: some View {
        ScrollView {
            preview
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) { actions }
        .background(Theme.background)
        .accessibilityAddTraits(.isModal)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(380), .large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled(asking)
        .onAppear {
            withAnimation(Motion.screen.delay(0.25)) { shown = true }
        }
    }

    private var preview: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Image(systemName: "checkmark")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 38, height: 38)
                    .background(LinearGradient(colors: [Theme.nightBottom, Theme.accent], startPoint: .top, endPoint: .bottom),
                                in: .rect(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(taskTitle)
                            .font(Theme.Typeface.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text("Now")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.muted)
                    }
                    Text("Starts in 5 min | \(taskTime)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
            .offset(y: shown || reduceMotion ? 0 : -14)
            .opacity(shown ? 1 : 0)
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Don't Miss Your Task!")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("Stay on track with gentle alerts about your tasks.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: Theme.Spacing.xxs) {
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
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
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
