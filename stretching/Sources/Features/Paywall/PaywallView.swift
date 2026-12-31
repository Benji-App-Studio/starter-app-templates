import SwiftUI

/// The soft paywall as a page of its own, behind every locked class and program: Noa in her room, and
/// the plans on the paper. The X closes it. Before the app opens, the same paper lies in the room of
/// `OnboardingView`.
struct PaywallView: View {
    let topic: PaywallTopic
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.now) private var now
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            let hour = RoomHour(at: now)
            GeometryReader { screen in
                VStack(spacing: 0) {
                    NoaOnMat(art: topic.art)
                        .frame(height: screen.size.height * (typeSize.isAccessibilitySize ? 0.12 : 0.21))
                        .anchorPreference(key: StageAnchor.self, value: .bounds) { $0 }
                        .padding(.top, Theme.Spacing.section)
                    PaywallPanel(topic: topic)
                        .padding(.bottom, screen.safeAreaInsets.bottom > 0 ? 0 : Theme.Spacing.sm)
                        .paper()
                }
                .overlay(alignment: .topTrailing) {
                    RoomButton(symbol: "xmark", label: "Close and continue free", hour: hour, action: onClose)
                        .padding(Theme.Spacing.md)
                }
                .backgroundPreferenceValue(StageAnchor.self) { anchor in
                    GeometryReader { room in
                        Room(hour: hour, horizonAt: anchor.map { room[$0].maxY - PlayerStage.horizon(in: room[$0].size) })
                    }
                    .ignoresSafeArea()
                }
            }
        }
    }
}
