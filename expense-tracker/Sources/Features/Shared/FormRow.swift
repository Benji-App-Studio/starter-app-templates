import SwiftUI

/// A planner form row: label on the left, value on the right, a solid hairline underneath.
struct FormRow<Value: View>: View {
    let title: String
    @ViewBuilder let value: Value

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                value
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
            }
            .frame(minHeight: Theme.Size.row)
            HairlineRule()
        }
        // The whole row is the target, not just its words: the gap in the middle is tappable too.
        .contentShape(.rect)
    }
}
