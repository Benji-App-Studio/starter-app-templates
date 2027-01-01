import SwiftUI

/// The big title at the top of a tab, with its actions on the right.
struct ScreenHeader<Trailing: View>: View {
    let title: String
    var message: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Theme.Typeface.poster)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                if let message {
                    Text(message)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.top, Theme.Spacing.xs)
    }
}
