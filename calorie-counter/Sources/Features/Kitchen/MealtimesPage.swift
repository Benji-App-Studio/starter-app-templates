import SwiftUI

/// Asks when the person eats, and only then iOS for permission. Without a tick there is no question at all.
struct MealtimesPage: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var notice: Notice?
    @State private var isAsking = false

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: "When do you eat?", detail: "Berry sends you one short message at these times. If the meal is in your log already, Berry stays quiet.")
                MealtimeRows(reminders: $model.reminders)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            Button(model.reminders.isOn ? "Remind me" : "Go on without", action: next)
                .buttonStyle(.primary)
                .disabled(isAsking)
            if model.reminders.isOn {
                Button("No messages, please") {
                    model.reminders.turnOff()
                    onNext()
                }
                .font(Theme.Typeface.calloutStrong)
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.target)
            }
        }
        .onAppear {
            guard !model.reminders.isOn, let hard = model.answers.hardMeal else { return }
            model.reminders[hard].isOn = true
        }
        .noticeAlert($notice)
        .onChange(of: notice) { old, new in if old != nil, new == nil { onNext() } }
    }

    private func next() {
        guard model.reminders.isOn else { return onNext() }
        isAsking = true
        Task {
            let permission = await Reminders.requestPermission()
            isAsking = false
            if permission == .granted { return onNext() }
            model.reminders.turnOff()
            notice = Notice(title: "No messages for now", message: "You can turn them on later in Settings, under Mealtimes.")
        }
    }
}
