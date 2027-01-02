import SwiftData
import SwiftUI

/// The first page: the flower of this cycle, what it says, and the one thing that fits the day.
struct FlowerView: View {
    let diary: Diary
    let screen: Screen
    /// The plans lie over it.
    let isCovered: Bool
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(FlowerStage.self) private var stage
    @State private var wordsEnd: CGFloat = 0
    @State private var isAway = false
    /// How much of the veil under the clock stands there, 0 to 1.
    @State private var veil = 0.0

    private var layout: SillLayout {
        let top = max(screen.safeTop + 96, wordsEnd + 10), wanted = screen.size.height - screen.foot
        return SillLayout(size: CGSize(width: screen.size.width, height: SillLayout.height(wanted: wanted, top: top, width: screen.size.width)), top: top)
    }

    private var pose: PosyPose? {
        guard model.showsPosy else { return nil }
        return clock.isNight ? .sleep : diary.book.isOnPeriod ? .cozy : .welcome
    }

    var body: some View {
        let layout = layout
        ScrollView {
            VStack(spacing: 0) {
                ZStack(alignment: .topLeading) {
                    SillScene(layout: layout, pose: pose, isPaused: isAway || isCovered)
                    FlowerWords(diary: diary)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, screen.safeTop + 6)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { new in
                            // While a day is held up the flower stays where it is.
                            wordsEnd = stage.chosen == nil ? new : max(new, wordsEnd)
                        }
                    PetalTouch(diary: diary, layout: layout)
                }
                // Pulled down, there is more sky.
                .background(alignment: .top) { model.homeTheme.top.frame(height: screen.size.height).offset(y: -screen.size.height) }
                FlowerButtons(diary: diary)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                TodayCards(diary: diary)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xl)
            }
            .padding(.bottom, Theme.Size.tabBar + screen.barLift + 24)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true)
        .ignoresSafeArea()
        .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y > layout.size.height * 0.8 } action: { _, away in isAway = away }
        .onScrollGeometryChange(for: Double.self) { min(1, max(0, ($0.contentOffset.y / 24 * 10).rounded() / 10)) } action: { _, new in veil = new }
        .overlay(alignment: .top) {
            Rectangle().fill(.ultraThinMaterial)
                .mask { LinearGradient(stops: [.init(color: .black, location: 0.6), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom) }
                .frame(height: screen.safeTop + 14)
                .opacity(veil)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .background(Theme.page)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .onDisappear { stage.choose(nil) }
    }
}
