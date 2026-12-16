import SwiftUI

/// The calendar behind the date chip under the time wheel.
struct DayPickerSheet: View {
    @Binding var day: Date
    let color: Color
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Text("Which day?")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Spacer()
                SheetCloseButton { dismiss() }
            }
            DatePicker("Day", selection: $day, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(color)
            PrimaryButton(title: "Done", fill: color) { dismiss() }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
