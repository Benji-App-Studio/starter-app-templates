import SwiftUI

/// The top of a tab: a centred serif italic title between two round buttons, in place of a
/// navigation bar title.
struct Masthead<Leading: View, Trailing: View>: View {
    let title: String
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            leading
                .frame(minWidth: Theme.Size.tap, alignment: .leading)
            Text(title)
                .font(Theme.Typeface.masthead)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .id(title)
                .transition(Uncovered())
                .accessibilityAddTraits(.isHeader)
            trailing
                .frame(minWidth: Theme.Size.tap, alignment: .trailing)
        }
        .padding(.horizontal, Theme.Spacing.discGutter)
        .padding(.vertical, Theme.Spacing.xxs)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
