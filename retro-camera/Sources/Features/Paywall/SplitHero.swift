import SwiftUI

/// One photo split down the middle: as shot on the left, with a film on the right. The film slides in.
/// The paywall's hero on the trial and plans steps.
struct SplitHero: View {
    let scene: String
    let after: EditRecipe

    @State private var progress = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func pictures(scene: String, after: EditRecipe) -> [SamplePicture] {
        [EditRecipe.original, after].map { SamplePicture(name: scene, recipe: $0, maxPixel: 1200) }
    }

    var body: some View {
        let pictures = Self.pictures(scene: scene, after: after)
        FilterSlide(progress: progress) {
            ScenePhoto(pictures[0], alignment: Alignment(horizontal: .center, vertical: .upperQuarter))
        } after: {
            ScenePhoto(pictures[1], alignment: Alignment(horizontal: .center, vertical: .upperQuarter))
        }
        .overlay(alignment: .top) {
            // The status bar is dark on light and light on dark, so the shade follows the look.
            LinearGradient(colors: [Theme.background.opacity(0.7), Theme.background.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 90)
        }
        .overlay(alignment: .bottom) {
            HStack {
                pill("Before", fill: Theme.Darkroom.unfiltered)
                Spacer()
                pill("After", fill: Theme.Darkroom.paperInk)
            }
            .padding(Theme.Spacing.md)
        }
        .clipped()
        .contentShape([.interaction, .accessibility], .rect)
        .onAppear {
            // The filter comes when the page is in place.
            withAnimation(reduceMotion ? nil : Motion.filter.delay(0.4)) { progress = 0.5 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The same photo before and after \(after.preset.name)")
    }

    private func pill(_ title: String, fill: Color) -> some View {
        Text(title)
            .font(Theme.Typeface.label.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, 6)
            .background(fill, in: .capsule)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
