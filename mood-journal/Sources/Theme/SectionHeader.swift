import SwiftUI

/// A section title with an optional trailing note or action, as on Home and Tests. At accessibility
/// text sizes the trailing view moves under the title so neither breaks mid-word.
struct SectionHeader<Trailing: View>: View {
    let title: String
    var symbol: String?
    var color: Color = Theme.ink
    @ViewBuilder var trailing: Trailing

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                titleRow
                trailing
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                titleRow
                Spacer(minLength: Theme.Spacing.xs)
                trailing
            }
        }
    }

    private var titleRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            if let symbol {
                Image(systemName: symbol).foregroundStyle(color)
            }
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(title: String, symbol: String? = nil, color: Color = Theme.ink) {
        self.init(title: title, symbol: symbol, color: color) { EmptyView() }
    }
}
