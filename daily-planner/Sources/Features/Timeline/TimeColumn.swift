import SwiftUI

/// The left column: start time, and the end time in a lighter tone for tasks with a length.
struct TimeColumn: View {
    let minute: Int
    var endMinute: Int?
    var emphasized = false

    var body: some View {
        VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
            Text(TimeText.compact(minute))
                .font(Theme.Typeface.micro.monospacedDigit())
                .foregroundStyle(emphasized ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.secondary))
            if let endMinute {
                Text(TimeText.compact(endMinute))
                    .font(Theme.Typeface.micro.monospacedDigit())
                    .foregroundStyle(Theme.muted)
            }
        }
        .frame(width: Theme.Size.timeColumn, alignment: .trailing)
        .padding(.top, Theme.Spacing.xxs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityHidden(true)
    }
}
