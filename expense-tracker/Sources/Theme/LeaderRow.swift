import SwiftUI

/// "Monthly budget ........ $2,750": a label, a dotted leader and the value in the right-hand
/// column, sitting on one baseline. VoiceOver reads it as one line. At accessibility text sizes the
/// value moves under the label and the leader goes, so neither side is squeezed or cut.
struct LeaderRow<Value: View>: View {
    let label: String
    var labelStyle = Theme.secondary
    @ViewBuilder let value: Value

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    labelText
                    value
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.xs) {
                    labelText
                        .lineLimit(2)
                        .layoutPriority(1)
                    DottedLeader()
                        .alignmentGuide(.lastTextBaseline) { dimensions in dimensions[.bottom] }
                    value
                        .layoutPriority(2)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var labelText: some View {
        Text(label)
            .font(Theme.Typeface.body)
            .foregroundStyle(labelStyle)
            .fixedSize(horizontal: false, vertical: true)
    }
}
