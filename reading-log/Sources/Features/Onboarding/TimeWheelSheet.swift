import SwiftUI

/// The reading time on the system wheel, in a short sheet with Done, as the reference does it.
struct TimeWheelSheet: View {
    @Binding var time: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            SheetHeader(title: "Reading time", symbol: "clock.fill") { dismiss() }
            DatePicker("Reading time", selection: $time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
            PrimaryButton(title: "Done") { dismiss() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.sm)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: time)
    }
}
