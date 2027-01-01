import SwiftUI

/// Four tabs and the + on one strip of paper. A short ink stroke lies under the open tab and slides
/// to the next one.
struct TabBar: View {
    let selection: AppTab
    let select: (AppTab) -> Void
    let add: () -> Void
    @Namespace private var ink

    var body: some View {
        HStack(spacing: 0) {
            tab(.envelopes)
            tab(.activity)
            addButton
            tab(.insights)
            tab(.accounts)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, Theme.Spacing.xs)
        .background {
            Capsule()
                .fill(Theme.card)
                .shadow(color: Theme.shadow, radius: 12, y: 4)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xxs)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    private func tab(_ tab: AppTab) -> some View {
        let isOpen = selection == tab
        return Button { select(tab) } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .symbolVariant(isOpen ? .fill : .none)
                    .font(.system(size: 18, weight: .medium))
                    .frame(height: 22)
                    .accessibilityHidden(true)
                Text(tab.title)
                    .font(Theme.Typeface.micro)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isOpen ? Theme.ink : Theme.secondary)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar)
            .overlay(alignment: .bottom) {
                if isOpen {
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: 20, height: 3)
                        .matchedGeometryEffect(id: "ink", in: ink)
                        .padding(.bottom, 5)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isOpen ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
    }

    private var addButton: some View {
        Button(action: add) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 50, height: 50)
                .background(Theme.accent, in: .circle)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle(depth: 0.92))
        .accessibilityLabel("New entry")
        .accessibilityShowsLargeContentViewer { Label("New entry", systemImage: "plus") }
    }
}
