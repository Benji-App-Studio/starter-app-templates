import SwiftUI

/// "Select date": a wheel for the day and time of an entry, with Done.
struct DateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var date: Date

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Text("Select date")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer()
                QuietButton(title: "Done", color: Theme.accent) { dismiss() }
            }
            DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.medium])
    }
}
