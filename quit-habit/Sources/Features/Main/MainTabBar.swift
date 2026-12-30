import SwiftUI

/// Progress · Diary · (+) · Circle · Explore. The + opens the action sheet.
struct MainTabBar: View {
    let selection: MainTab
    let onSelect: (MainTab) -> Void
    let onPlus: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            item(.progress)
            item(.diary)
            PlusButton(action: onPlus)
                .frame(maxWidth: .infinity)
            item(.circle)
            item(.explore)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.tabBar)
        .background(Theme.surface)
        .overlay(alignment: .top) {
            Theme.hairline.frame(height: 1)
        }
    }

    private func item(_ tab: MainTab) -> some View {
        MainTabItem(tab: tab, isSelected: selection == tab) {
            onSelect(tab)
        }
        .frame(maxWidth: .infinity)
    }
}
