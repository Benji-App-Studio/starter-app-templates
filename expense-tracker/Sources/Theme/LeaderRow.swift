import SwiftUI

/// "Monthly budget ........ $2,750": a label, a dotted leader and the value in the right-hand
/// column, sitting on one baseline. VoiceOver reads it as one line.
struct LeaderRow<Value: View>: View {
    let label: String
    var labelStyle = Theme.secondary
    @ViewBuilder let value: Value

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Theme.Typeface.body)
                .foregroundStyle(labelStyle)
                .lineLimit(2)
                .layoutPriority(1)
            DottedLeader()
                .alignmentGuide(.lastTextBaseline) { dimensions in dimensions[.bottom] }
            value
                .layoutPriority(2)
        }
        .accessibilityElement(children: .combine)
    }
}
