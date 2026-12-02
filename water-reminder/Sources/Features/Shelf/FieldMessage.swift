import SwiftUI

/// The one line under a field: quiet help, or the problem in the destructive colour with a symbol so
/// it does not rely on colour alone. Always present, so nothing moves when it changes.
struct FieldMessage: View {
    let text: String
    let isProblem: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Image(systemName: isProblem ? "exclamationmark.circle" : "info.circle")
                .accessibilityHidden(true)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
        }
        .font(Theme.Typeface.subheadline)
        .foregroundStyle(isProblem ? Theme.destructive : Theme.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.quick, value: isProblem)
    }
}
