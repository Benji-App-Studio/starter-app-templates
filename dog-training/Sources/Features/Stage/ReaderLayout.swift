import SwiftUI

/// The full-screen layout of lessons, training and pledges: Biscuit's stage on top with the header over
/// it, the words on a sheet that covers its foot, and a bar with the main button. Between two pages only
/// the stage and the words change; the header, the sheet and the button stand still.
struct ReaderLayout<Header: View, Prop: View, Words: View, Foot: View>: View {
    let scene: SceneArt
    let place: Double
    let pose: MascotPose
    /// The words' own identity: a new one lets the old words leave and brings the next ones in.
    let page: AnyHashable
    var forward = true
    /// The end of a lesson gives Biscuit more room.
    var isBig = false
    /// The stage's part of the height, for a page with much to show under it.
    var fraction: CGFloat?
    var x: CGFloat = 0.5
    @ViewBuilder let header: Header
    /// Something on the stage with Biscuit, like the bowl.
    @ViewBuilder let prop: Prop
    @ViewBuilder let words: Words
    @ViewBuilder let foot: Foot

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { screen in
            let top = screen.safeAreaInsets.top
            let stage = stageHeight(screen.size.height)
            VStack(spacing: -Theme.Radius.sheet) {
                SceneStage(scenes: [scene], place: place, pose: pose, size: stage * (isBig ? 0.62 : 0.74), x: x)
                    .overlay(alignment: .bottom) {
                        prop.padding(.bottom, Theme.Radius.sheet)
                    }
                    .frame(height: top + stage + Theme.Radius.sheet)
                    .overlay(alignment: .top) {
                        header
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.top, top)
                    }
                VStack(spacing: 0) {
                    ZStack {
                        words
                            .id(page)
                            .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(StepSwap(forward: forward)))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    SceneFootBar { foot }
                }
                .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Theme.background.ignoresSafeArea())
    }

    private func stageHeight(_ height: CGFloat) -> CGFloat {
        if typeSize.isAccessibilitySize { return min(height * 0.2, 150) }
        if isBig { return height * 0.5 }
        if let fraction { return height * fraction }
        return height < 700 ? height * 0.31 : height * 0.41
    }
}

/// The words of one page: a heading, the text and what follows it. They come in one after the other.
struct ReaderWords<More: View>: View {
    var kicker: String?
    let title: String
    let text: String
    var tip: String?
    var centered = false
    @ViewBuilder let more: More

    var body: some View {
        ScrollView {
            VStack(alignment: centered ? .center : .leading, spacing: Theme.Spacing.md) {
                VStack(alignment: centered ? .center : .leading, spacing: Theme.Spacing.xs) {
                    if let kicker {
                        Text(kicker)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                    }
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                .comesIn(0)
                Text(text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(4)
                    .comesIn(1)
                if let tip { TipNote(text: tip).comesIn(2) }
                more.comesIn(3)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(centered ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}
