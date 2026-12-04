import SwiftUI

/// A month, day and year wheel.
struct BirthdayStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var date = Profile.defaultBirthday

    private var range: ClosedRange<Date> {
        let calendar = Calendar.current
        let oldest = calendar.date(byAdding: .year, value: -100, to: .now) ?? .now
        let youngest = calendar.date(byAdding: .year, value: -16, to: .now) ?? .now
        return oldest...youngest
    }

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            DatePicker("Birthday", selection: $date, in: range, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .card()
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear {
            date = model.profile.birthday
            save()
        }
        .onChange(of: date) { save() }
    }

    private func save() {
        model.setAnswer(Profile.dateFormatter.string(from: date), for: Profile.Key.birthday)
    }
}
