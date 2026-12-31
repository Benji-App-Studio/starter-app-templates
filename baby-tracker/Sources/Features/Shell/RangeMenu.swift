import SwiftUI

/// "7 days ⌄": the range of Trends, in the header and on a metric's own page.
struct RangeMenu: View {
    @Environment(Navigator.self) private var navigator

    var body: some View {
        @Bindable var navigator = navigator
        Menu {
            Picker("Range", selection: $navigator.range) {
                ForEach(TrendRange.allCases) { Text($0.longTitle).tag($0) }
            }
        } label: {
            HStack(spacing: Theme.Spacing.xxs) {
                Text(navigator.range.longTitle)
                    .contentTransition(.numericText())
                Image(systemName: "chevron.down").font(.caption.weight(.semibold))
            }
            .font(Theme.Typeface.callout.weight(.medium))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.headerButton)
            .background(Theme.surface, in: .capsule)
            .frame(minHeight: Theme.Size.minTap)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.Typeface.limit)
        .accessibilityLabel("Range, \(navigator.range.longTitle)")
        .sensoryFeedback(.selection, trigger: navigator.range)
    }
}
