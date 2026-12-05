import SwiftUI

/// "Start Time  Today 3:00 PM" with the system compact picker.
struct DateRow: View {
    let label: String
    @Binding var date: Date
    var components: DatePickerComponents = [.date, .hourAndMinute]
    var range: ClosedRange<Date> = Date.distantPast...Date.now.addingTimeInterval(86_400 * 366)

    var body: some View {
        FormRow(label: label) {
            DatePicker(label, selection: $date, in: range, displayedComponents: components)
                .labelsHidden()
                .tint(Theme.accent)
        }
    }
}
