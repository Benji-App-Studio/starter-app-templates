import SwiftUI

/// "0/4 Develop healthy habits" style heading, with an optional SEE ALL.
struct SectionTitle: View {
    let title: String
    var done: Int?
    var total: Int?
    var color: Color = Theme.ink
    var font: Font = Theme.Typeface.title2
    var action: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if let done, let total { CountChip(done: done, total: total, tint: color == Theme.ink ? Theme.accent : color) }
            Text(title)
                .font(font)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let action { TextAction(title: "SEE ALL", color: Theme.accentInk, action: action) }
        }
    }
}
