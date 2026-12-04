import SwiftUI

/// A section title with an optional trailing note or action, as on Home and Tests.
struct SectionHeader<Trailing: View>: View {
    let title: String
    var symbol: String?
    var color: Color = Theme.ink
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            if let symbol {
                Image(systemName: symbol).foregroundStyle(color)
            }
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(color)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(title: String, symbol: String? = nil, color: Color = Theme.ink) {
        self.init(title: title, symbol: symbol, color: color) { EmptyView() }
    }
}
