import SwiftUI

/// The three tabs in one glass capsule, and the button everybody comes for beside it.
struct TabBar: View {
    @Binding var selection: AppTab
    let onAdd: () -> Void
    @Namespace private var field
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let height: CGFloat = 62

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in
                    tabButton(tab)
                }
            }
            .padding(Theme.Spacing.xxs)
            .frame(height: Self.height)
            .glassEffect(.regular, in: .capsule)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isTabBar)
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.onButton)
                    .frame(width: Self.height, height: Self.height)
                    .background(Theme.button, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(.press)
            .accessibilityLabel("Add food")
            .accessibilityShowsLargeContentViewer { Label("Add food", systemImage: "plus") }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = tab == selection
        return Button {
            withAnimation(Motion.reduced(Motion.slide, reduceMotion)) { selection = tab }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.symbol)
                    .symbolVariant(isSelected ? .fill : .none)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(height: 24)
                Text(tab.title).font(.system(.caption2, design: .rounded).weight(.bold)).lineLimit(1)
            }
            .foregroundStyle(isSelected ? Theme.accentInk : Theme.ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if isSelected {
                    Capsule().fill(Theme.picked).matchedGeometryEffect(id: "field", in: field).transition(.identity)
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.press)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
    }
}
