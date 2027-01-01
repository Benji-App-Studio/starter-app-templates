import SwiftUI

/// Four names and icons on their own piece of paper. Dot sits on the open tab, rolls to the next one,
/// and jumps when the whole day is done.
struct TabBar: View {
    let selection: AppTab
    let select: (AppTab) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button { select(tab) } label: {
                    VStack(spacing: 2) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 19, weight: .semibold))
                            .frame(height: Theme.Size.tabDot)
                            .opacity(selection == tab ? 0 : 1)
                            .accessibilityHidden(true)
                        Text(tab.title)
                            .font(Theme.Typeface.micro)
                            .lineLimit(1)
                    }
                    .foregroundStyle(selection == tab ? Theme.ink : Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tabBar)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selection == tab ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                    if tab == .wall { model.places.wall = frame }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .overlay(alignment: .topLeading) { dot }
        .background {
            Capsule()
                .fill(Theme.paper)
                .shadow(color: Theme.shadow, radius: 12, y: 4)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xxs)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    private var dot: some View {
        GeometryReader { proxy in
            let step = proxy.size.width / CGFloat(AppTab.allCases.count)
            DotBall(mood: .smile, isAwake: true)
                .frame(width: Theme.Size.tabDot, height: Theme.Size.tabDot)
                .rotationEffect(.degrees(360 * Double(selection.rawValue)))
                .modifier(Hop(trigger: model.cheers, height: 26))
                .position(x: step * (CGFloat(selection.rawValue) + 0.5), y: 7 + Theme.Size.tabDot / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
