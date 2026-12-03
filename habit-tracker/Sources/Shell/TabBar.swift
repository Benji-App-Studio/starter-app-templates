import SwiftUI

/// Five icons, no labels. The selected Home icon turns into a pink + to add a habit.
struct TabBar: View {
    let selection: AppTab
    let select: (AppTab) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button { select(tab) } label: {
                    icon(tab)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tab == .home && selection == .home ? "Add habit" : tab.title)
                .accessibilityAddTraits(selection == tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        // Home turning into + (and back) crossfades with a slight scale instead of popping.
        .animation(Motion.quick, value: selection)
        .background(Theme.surface.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: Theme.Line.hairline)
        }
    }

    @ViewBuilder
    private func icon(_ tab: AppTab) -> some View {
        if tab == .home, selection == .home {
            Image(systemName: "plus")
                .font(.system(size: Theme.Size.tabIcon, weight: .bold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.accent, in: .circle)
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: Motion.morphScale)))
        } else {
            Image(systemName: tab.symbol)
                .font(.system(size: Theme.Size.tabIcon, weight: .semibold))
                .foregroundStyle(selection == tab ? Theme.accent : Theme.muted)
                .transition(.opacity)
        }
    }
}
