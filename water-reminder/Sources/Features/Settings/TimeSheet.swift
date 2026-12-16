import SwiftUI

/// From or Until for reminders: a time wheel in a short sheet with its title and DONE.
struct TimeSheet: View {
    let title: String
    @Binding var time: Date

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.accentInk)
                .accessibilityAddTraits(.isHeader)
            DatePicker(title, selection: $time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
            PillButton(title: "DONE", height: Theme.Size.pillButtonLarge, font: Theme.Typeface.buttonLarge) { dismiss() }
                .frame(minWidth: Theme.Size.pillWidth)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Size.closeButton + Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .topTrailing) {
            CloseButton { dismiss() }
                .padding(.trailing, Theme.Spacing.xs)
                .padding(.top, Theme.Spacing.xs)
        }
        .background(Theme.background)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(Theme.Size.timeSheet), .large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
