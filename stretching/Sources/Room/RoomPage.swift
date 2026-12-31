import SwiftUI

/// A page that starts in Noa's room: she stands on her mat, words lie on the floor in front of her, and
/// the rest of the page is a sheet of paper with round corners that slides up over the room.
struct RoomPage<Floor: View, Page: View>: View {
    let art: String
    let hour: RoomHour
    /// When a class starts, the paper goes down, Noa glides away and only the room stays.
    let start: ClassStart
    /// The part of the screen height that Noa gets.
    var stage: CGFloat = 0.34
    @ViewBuilder let floor: Floor
    @ViewBuilder let page: Page

    @State private var isOverRoom = false
    @State private var isAtTop = true
    @State private var position = ScrollPosition()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLeaving: Bool { start.isLeaving }
    /// Light words on an evening wall, dark words on a morning wall, and the app's own over the paper.
    private var barScheme: ColorScheme? { isOverRoom ? (hour.isDim ? .dark : .light) : nil }

    var body: some View {
        GeometryReader { screen in
            let top = screen.safeAreaInsets.top
            let full = screen.size.height + top + screen.safeAreaInsets.bottom
            let stage = typeSize.isAccessibilitySize ? Room.smallStage : stage
            let horizon = Room.pageHorizon(width: screen.size.width, height: full, top: top, stage: stage)
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: Theme.Spacing.md) {
                        NoaOnMat(art: art, isPlaying: isAtTop && !isLeaving)
                            .frame(height: max(170, full * stage))
                            .offset(x: isLeaving && !reduceMotion ? -screen.size.width * 1.2 : 0)
                            .opacity(isLeaving && reduceMotion ? 0 : 1)
                        floor
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .opacity(isLeaving ? 0 : 1)
                    }
                    .padding(.top, top + Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.xl)
                    .background(alignment: .top) {
                        Room(hour: hour, horizonAt: horizon)
                            .padding(.bottom, -Theme.Radius.sheet)
                            // The room goes on above the page when you pull it down.
                            .visualEffect { content, proxy in
                                let pull = max(0, proxy.frame(in: .scrollView).minY)
                                return content.scaleEffect(1 + pull / 600, anchor: .bottom)
                            }
                    }
                    page
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.xl)
                        .padding(.bottom, Theme.Spacing.section)
                        .background {
                            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                                .fill(Theme.background)
                                // More paper below, for a short page and for the bounce.
                                .padding(.bottom, -full)
                        }
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .scrollView).minY } action: { y in
                            isOverRoom = y > top + 24
                            isAtTop = y > full * 0.2
                        }
                        .offset(y: isLeaving && !reduceMotion ? full : 0)
                        .opacity(isLeaving && reduceMotion ? 0 : 1)
                }
            }
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .scrollEdgeEffectHidden(isOverRoom, for: .top)
            .scrollDisabled(isLeaving)
            .ignoresSafeArea(edges: .top)
            .onChange(of: horizon, initial: true) { start.horizon = horizon }
            .onChange(of: isLeaving) {
                if isLeaving { withAnimation(Motion.leave) { position.scrollTo(edge: .top) } }
            }
            .background(alignment: .top) {
                // The floor goes on under the paper, so it is there when the paper leaves. Over the
                // paper the top bar needs paper behind it.
                (isOverRoom ? hour.floor : Theme.background).ignoresSafeArea()
            }
        }
        .toolbar(isLeaving ? .hidden : .automatic, for: .navigationBar, .tabBar)
        .toolbarColorScheme(barScheme, for: .navigationBar)
    }
}
