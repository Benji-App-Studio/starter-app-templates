import SwiftUI

/// A page with Biscuit's scene on top and the words on a sheet that comes up over its foot. The scene
/// stretches when the page is pulled down. Used by courses, commands and articles.
struct SceneSheet<Content: View>: View {
    let pose: MascotPose
    var fill: Color = Theme.background
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize
    /// How far the page is pulled past its top.
    @State private var pull: CGFloat = 0

    var body: some View {
        GeometryReader { screen in
            let top = screen.safeAreaInsets.top
            let height = top + (typeSize.isAccessibilitySize ? Theme.Size.sceneSmall : Theme.Size.scene)
            ScrollView {
                VStack(spacing: -Theme.Radius.sheet) {
                    SceneStage(scenes: [pose.scene], place: pose.spot, pose: pose, size: (height - top) * 0.86)
                        .frame(height: height + pull)
                        .padding(.top, -pull)
                    content
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.xl)
                        .padding(.bottom, Theme.Spacing.section)
                        .frame(maxWidth: .infinity, minHeight: max(screen.size.height + top - height + Theme.Radius.sheet, 0), alignment: .topLeading)
                        .background(fill, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
                }
            }
            .scrollIndicators(.hidden)
            .onScrollGeometryChange(for: CGFloat.self) { max(-$0.contentOffset.y - $0.contentInsets.top, 0) } action: { _, new in pull = new }
            .ignoresSafeArea(edges: .top)
        }
        .background(fill.ignoresSafeArea())
    }
}
