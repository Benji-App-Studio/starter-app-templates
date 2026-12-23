import SwiftUI

/// "I usually start eating at… and finish my last meal by…". The finish time becomes the hour
/// fasts start.
struct EatingWindowStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var start = Date.now
    @State private var end = Date.now

    var body: some View {
        StepScaffold(title: title, placement: .center) {
            VStack(spacing: Theme.Spacing.md) {
                windowPicker("I usually start eating at…", selection: $start)
                windowPicker("And finish my last meal by…", selection: $end)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear {
            let profile = model.profile
            start = FastCalendar.time(hour: profile.eatStart / 60, minute: profile.eatStart % 60)
            end = FastCalendar.time(hour: profile.eatEnd / 60, minute: profile.eatEnd % 60)
            save()
        }
        .onChange(of: start) { save() }
        .onChange(of: end) { save() }
    }

    private func windowPicker(_ label: String, selection: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            DatePicker(label, selection: selection, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.wheel * 0.8)
                .clipped()
        }
        .card()
    }

    private func save() {
        let calendar = Calendar.current
        let minutes = { (date: Date) in calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date) }
        model.setAnswer(String(minutes(start)), for: Profile.Key.eatStart)
        model.setAnswer(String(minutes(end)), for: Profile.Key.eatEnd)
    }
}
