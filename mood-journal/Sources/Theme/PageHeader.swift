import SwiftUI

/// A screen's serif title with a quiet line above it (a date, a count). Leading, like a journal page.
struct PageHeader<Accessory: View>: View {
    var overline: String?
    let title: String
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                if let overline {
                    Text(overline)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            accessory
        }
    }
}

extension PageHeader where Accessory == EmptyView {
    init(overline: String? = nil, title: String) {
        self.init(overline: overline, title: title) { EmptyView() }
    }
}
