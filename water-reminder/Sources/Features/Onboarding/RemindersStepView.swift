import SwiftUI

/// Smart reminders: the heading, a scene in a speech bubble with a sample notification sliding in,
/// then the permission ask behind one button. SKIP sits in the top corner (`OnboardingView`).
struct RemindersStepView: View {
    let onNext: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var asking = false
    @State private var shows = false

    var body: some View {
        VStack(spacing: 0) {
            if typeSize.isAccessibilitySize {
                ScrollView { copy }
                    .scrollBounceBehavior(.basedOnSize)
            } else {
                copy
                Spacer(minLength: Theme.Spacing.xl)
                scene
                Spacer(minLength: Theme.Spacing.xl)
            }
            PillButton(title: "Remind me to drink", isLoading: asking, height: Theme.Size.pillButtonLarge,
                       tracking: 0, action: ask)
                .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section * 2)
                .padding(.horizontal, Theme.Spacing.section)
                .padding(.bottom, Theme.Spacing.md)
        }
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(Motion.step) { shows = true }
        }
        .haptic(.impact(weight: .light), trigger: shows, enabled: settings.haptics) { _, new in new }
    }

    private var copy: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Gentle nudges")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("A friendly note through the day, skipped when you just had a drink.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
        .padding(.top, Theme.Spacing.section + Theme.Spacing.xs)
        .padding(.horizontal, Theme.Spacing.section)
    }

    private var scene: some View {
        Color.clear
            .overlay {
                Image(decorative: "reminders-scene")
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(SpeechBubble(radius: Theme.Radius.bubble, tail: Theme.Size.bubbleTail))
            .overlay(alignment: .top) {
                NotificationPreview(title: ReminderConfig.sampleTitle, message: ReminderConfig.bodies[1], compact: true)
                    .padding(Theme.Spacing.md)
                    .offset(y: shows || reduceMotion ? 0 : -24)
                    .opacity(shows ? 1 : 0)
            }
            .frame(maxWidth: Theme.Size.reminderCard, maxHeight: Theme.Size.reminderCard * 1.2)
            .padding(.horizontal, Theme.Spacing.section + Theme.Spacing.xxs)
            .accessibilityElement(children: .contain)
    }

    private func ask() {
        asking = true
        Task {
            let granted = await Reminders.requestPermission()
            settings.remindersEnabled = granted
            asking = false
            onNext()
        }
    }
}
