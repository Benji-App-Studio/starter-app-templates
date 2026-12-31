import SwiftUI

/// The top of every tab. It stays where it is while the pages slide: the profile on the left (or the
/// tab's name for Guides and Account) and the tab's own buttons on the right.
struct PageHeader: View {
    let tab: AppTab
    let profile: Profile
    let babies: [Baby]

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ZStack(alignment: .leading) {
                if tab.followsProfile {
                    ProfileSwitcher(profile: profile, babies: babies)
                        .transition(WordSwap())
                } else {
                    Text(tab.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                        .id(tab)
                        .transition(WordSwap())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ZStack(alignment: .trailing) {
                switch tab {
                case .activity: ActivityButtons().transition(WordSwap())
                case .history: HistoryButtons(profile: profile).transition(WordSwap())
                case .trends:
                    if !profile.isParent { RangeMenu().transition(WordSwap()) }
                case .guides, .account: EmptyView()
                }
            }
        }
        .frame(minHeight: Theme.Size.header)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xxs)
        .background(Theme.background, ignoresSafeAreaEdges: .top)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
