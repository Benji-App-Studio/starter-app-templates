import SwiftUI

/// "0/4 Develop healthy habits" style heading, with an optional SEE ALL.
struct SectionTitle: View {
    let title: String
    var done: Int?
    var total: Int?
    var color: Color = Theme.ink
    var font: Font = Theme.Typeface.title2
    var action: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        layout {
            if let done, let total { CountChip(done: done, total: total, tint: color == Theme.ink ? Theme.accent : color) }
            Text(title)
                .font(font)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer() }
            if let action { TextAction(title: "SEE ALL", color: Theme.accentInk, action: action) }
        }
    }
}
