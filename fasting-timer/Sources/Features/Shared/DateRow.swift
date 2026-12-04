import SwiftUI

/// A titled date or time picker in a card. The title sits beside the picker, or above it at
/// accessibility text sizes so neither is squeezed.
struct DateRow: View {
    let title: String
    @Binding var selection: Date
    var components: DatePickerComponents = .date
    var latest: Date?

    @Environment(\.dynamicTypeSize) private var typeSize

    private var stacked: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if !stacked { Spacer(minLength: Theme.Spacing.xs) }
            picker
                .labelsHidden()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    @ViewBuilder private var picker: some View {
        if let latest {
            DatePicker(title, selection: $selection, in: ...latest, displayedComponents: components)
        } else {
            DatePicker(title, selection: $selection, displayedComponents: components)
        }
    }
}
