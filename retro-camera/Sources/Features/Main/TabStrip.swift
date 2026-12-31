import SwiftUI

/// The pages of the five tabs, side by side on one strip of film, with the tab bar floating over them.
/// A page is built when it is first opened and keeps its place after that.
struct TabStrip: View {
    @Environment(StudioModel.self) private var studio
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The tab on screen; it follows `studio.tab`.
    @State private var open = AppTab.roll
    @State private var last: AppTab?
    @State private var visited: Set<AppTab> = [.roll]
    /// The look of the paper pages. The camera turns the whole window dark, and a page that is still on
    /// its way out must not change with it.
    @State private var paperScheme: ColorScheme?

    var body: some View {
        GeometryReader { proxy in
            // Over the home bar the tab bar sinks a little; without one it keeps clear of the edge.
            let lift: CGFloat = proxy.safeAreaInsets.bottom > 0 ? -Theme.Spacing.sm : Theme.Spacing.xs
            ZStack(alignment: .bottom) {
                ForEach(AppTab.allCases) { tab in
                    if visited.contains(tab) {
                        page(tab)
                            .environment(\.colorScheme, tab == .camera ? .dark : paperScheme ?? colorScheme)
                            .modifier(TabPlace(place: (tab.rawValue - open.rawValue).signum(),
                                               isShown: tab == open || tab == last))
                            .transition(.identity)
                    }
                }
                .environment(\.tabBarRoom, Theme.Size.tabBar + lift)
                if !studio.isPrintOpen {
                    TabBar(selection: open) { studio.tab = $0 }
                        .environment(\.colorScheme, open == .camera ? .dark : paperScheme ?? colorScheme)
                        .padding(.bottom, lift)
                        .transition(Drawer(edge: .bottom))
                }
            }
            .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: studio.isPrintOpen)
        }
        .onChange(of: studio.tab) { Task { await wind() } }
        .onChange(of: colorScheme, initial: true) { _, scheme in
            if studio.tab != .camera { paperScheme = scheme }
        }
        .sensoryFeedback(.selection, trigger: studio.tab)
    }

    @ViewBuilder
    private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .roll: RollView()
        case .collage: CollageView()
        case .camera: CameraView(isActive: open == .camera && !studio.isCovered)
        case .mixes: MixesView()
        case .films: FilmsView()
        }
    }

    private func wind() async {
        // A new page is built beside the screen first, so it comes in like the others.
        if visited.insert(studio.tab).inserted { try? await Task.sleep(for: Motion.beforeNewTab) }
        guard studio.tab != open else { return }
        last = open
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { open = studio.tab }
    }
}
