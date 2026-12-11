import SwiftUI

/// Choose a level and a reminder time, then Start program. Asking for notification permission
/// happens here, only if Reminders is switched on.
struct JoinProgramSheet: View {
    let program: StretchProgram
    let onJoined: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var level = Level.beginner
    @State private var time = ReminderClock.date(from: 19 * 60)
    @State private var remind = true
    @State private var isJoining = false
    @State private var joined = false

    var body: some View {
        NavigationStack {
            if joined {
                JoinedCard(program: program) {
                    dismiss()
                    onJoined()
                }
                .background(Theme.background)
                .transition(.opacity)
            } else {
                form
            }
        }
        .animation(Motion.step, value: joined)
        .presentationDetents([.large])
        .onAppear {
            level = model.level
            time = ReminderClock.date(from: model.reminderMinutes)
        }
    }

    private var form: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text(program.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)

                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Your level").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        ForEach(Level.allCases) { option in
                            LevelRow(level: option, isSelected: level == option) { level = option }
                        }
                    }

                    VStack(spacing: 0) {
                        Toggle("Reminders", isOn: $remind)
                            .font(Theme.Typeface.body)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                        if remind {
                            Divider().overlay(Theme.hairline)
                            DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                                .font(Theme.Typeface.body)
                                .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
                        }
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .animation(Motion.step, value: remind)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Start program", isLoading: isJoining) { join() }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(Theme.background)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: level)
    }

    private func join() {
        isJoining = true
        Task {
            model.level = level
            model.activeProgramID = program.id
            model.reminderMinutes = ReminderClock.minutes(from: time)
            if remind {
                let permission = await Reminders.requestPermission()
                model.reminderOn = permission == .granted
            } else {
                model.reminderOn = false
            }
            await Reminders.applyDaily(isOn: model.reminderOn, minutes: model.reminderMinutes, programTitle: program.title)
            isJoining = false
            joined = true
        }
    }
}
