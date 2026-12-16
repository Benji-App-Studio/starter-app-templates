import SwiftUI

/// A short sheet: choose a level and a reminder time, then Start program. Asking for notification
/// permission happens here, only if Reminders is switched on.
struct JoinProgramSheet: View {
    let program: StretchProgram
    let onJoined: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var level = Level.beginner
    @State private var time = ReminderClock.date(from: 19 * 60)
    @State private var remind = true
    @State private var pickingTime = false
    @State private var isJoining = false
    @State private var joined = false
    @State private var detent = PresentationDetent.medium

    var body: some View {
        ZStack {
            if joined {
                JoinedCard(program: program) {
                    dismiss()
                    onJoined()
                }
                .transition(.opacity)
            } else {
                form
            }
        }
        .background(Theme.background)
        .animation(Motion.step, value: joined)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium, .large], selection: $detent)
        .presentationDragIndicator(.visible)
        .onAppear {
            level = model.level
            time = ReminderClock.date(from: model.reminderMinutes)
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SheetHeader(title: program.title) { dismiss() }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Menu {
                        Picker("Your level", selection: $level) {
                            ForEach(Level.allCases) { Text($0.title).tag($0) }
                        }
                    } label: {
                        OutlinedField(label: "Your level", value: level.title, symbol: "chevron.up.chevron.down")
                    }
                    .accessibilityLabel("Your level, \(level.title)")
                    Text(level.detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .padding(.leading, Theme.Spacing.xxs)
                }

                VStack(spacing: Theme.Spacing.sm) {
                    Toggle("Reminders", isOn: $remind)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.tapTarget)
                    if remind {
                        FieldButton(label: "Remind me at", value: time.formatted(date: .omitted, time: .shortened),
                                    symbol: "clock", isActive: pickingTime) {
                            pickingTime.toggle()
                            if pickingTime { detent = .large }
                        }
                        if pickingTime {
                            DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .animation(Motion.step, value: remind)
                .animation(Motion.step, value: pickingTime)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start program", isLoading: isJoining) { join() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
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
            detent = .medium
            joined = true
        }
    }
}
