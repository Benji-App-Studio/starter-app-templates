import SwiftUI

/// "Select date range" for a custom reading report.
struct DateRangeSheet: View {
    let onDone: (ReportRange) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var start = DayKey.date(daysFromToday: -14)
    @State private var end = Date.now

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Select date range", symbol: "calendar") { dismiss() }
            VStack(spacing: Theme.Spacing.xs) {
                DatePicker("From", selection: $start, in: ...end, displayedComponents: .date)
                DatePicker("To", selection: $end, in: start...Date.now, displayedComponents: .date)
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            PrimaryButton(title: "Done") {
                dismiss()
                onDone(ReportRange(start: start, end: end, isWeekly: false))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
    }
}
