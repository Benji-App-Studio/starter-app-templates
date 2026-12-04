import SwiftUI

/// Smart reminders: a sample notification over the scene, then the permission ask behind one button.
struct RemindersStepView: View {
    let onNext: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var asking = false
    @State private var shows = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ZStack(alignment: .top) {
                if !typeSize.isAccessibilitySize {
                    Color.clear
                        .overlay {
                            Image("reminders-scene")
                                .resizable()
                                .scaledToFill()
                        }
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .accessibilityHidden(true)
                }
                NotificationPreview(title: ReminderConfig.sampleTitle, message: ReminderConfig.bodies[1])
                    .padding(Theme.Spacing.md)
                    .offset(y: shows || reduceMotion ? 0 : -24)
                    .opacity(shows ? 1 : 0)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section + Theme.Spacing.md)
            .layoutPriority(-1)
            if typeSize.isAccessibilitySize {
                ScrollView { copy }
                    .scrollBounceBehavior(.basedOnSize)
            } else {
                copy
            }
            VStack(spacing: Theme.Spacing.xxs) {
                PillButton(title: "TURN ON REMINDERS", systemImage: "bell.fill", isLoading: asking, expands: true, action: ask)
                TextAction(title: "SKIP", action: onNext)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(Motion.step) { shows = true }
        }
        .haptic(.impact(weight: .light), trigger: shows, enabled: settings.haptics) { _, new in new }
    }

    private var copy: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("Gentle nudges")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("A friendly note through the day, skipped when you just had a drink.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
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
