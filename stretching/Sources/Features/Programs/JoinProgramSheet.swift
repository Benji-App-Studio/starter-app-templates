import SwiftUI

/// Join a program: your level and a time for the reminder. The sheet is as high as its content.
struct JoinProgramSheet: View {
    let program: StretchProgram
    let onJoined: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var level = Level.beginner
    @State private var time = ReminderClock.date(from: 19 * 60)
    @State private var remind = false
    @State private var isJoining = false
    @State private var joined = false
    @State private var isReminderSet = true
    @State private var height: CGFloat = 460

    var body: some View {
        ZStack {
            if joined {
                JoinedCard(program: program) {
                    dismiss()
                    onJoined()
                    if !isReminderSet { model.sayNotificationsAreOff() }
                }
                .transition(reduceMotion ? AnyTransition(.opacity) : AnyTransition(GlideTransition()))
            } else {
                form.transition(reduceMotion ? AnyTransition(.opacity) : AnyTransition(GlideTransition()))
            }
        }
        .animation(reduceMotion ? Motion.step : Motion.glide, value: joined)
        .clipped()
        .presentationBackground(Theme.background)
        .presentationDetents([.height(height), .large])
        .presentationDragIndicator(.visible)
        .onAppear {
            level = model.level
            remind = model.reminderOn
            time = ReminderClock.date(from: model.reminderMinutes)
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SheetHeader(title: program.title) { dismiss() }
                Menu {
                    Picker("Your level", selection: $level) {
                        ForEach(Level.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Your level: \(level.title)").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Text(level.detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: Theme.Spacing.xs)
                        Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Theme.secondary)
                            .accessibilityHidden(true)
                    }
                    .card()
                }
                ReminderPicker(isOn: $remind, time: $time)
                PrimaryButton(title: "Start program", isLoading: isJoining, action: join)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 + 12 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .sensoryFeedback(.selection, trigger: level)
    }

    private func join() {
        isJoining = true
        Task {
            model.level = level
            isReminderSet = await model.join(program, remind: remind, at: ReminderClock.minutes(from: time))
            isJoining = false
            joined = true
        }
    }
}
