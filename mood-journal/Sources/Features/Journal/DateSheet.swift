import SwiftUI

/// "Select date": a centred title, a wheel for the day and time of an entry, and Done at the bottom.
struct DateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var date: Date

    var body: some View {
        VStack(spacing: 0) {
            Text("Select date")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.md)
            Divider()
            DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxHeight: .infinity)
            Button { dismiss() } label: {
                Text("Done")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.fill, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .presentationDetents([.height(Theme.Size.dateSheet)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
