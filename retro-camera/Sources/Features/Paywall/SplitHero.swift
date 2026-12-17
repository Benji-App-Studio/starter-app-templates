import SwiftUI

/// One photo split down the middle: as shot on the left, with a film on the right. The paywall's
/// hero on the trial and plans steps.
struct SplitHero: View {
    let scene: String
    let after: EditRecipe

    var body: some View {
        ZStack {
            ScenePhoto(name: scene, recipe: .original, maxPixel: 1200)
            ScenePhoto(name: scene, recipe: after, maxPixel: 1200)
                .mask {
                    HStack(spacing: 0) {
                        Color.clear
                        Color.black
                    }
                }
            Rectangle()
                .fill(.white)
                .frame(width: 2)
        }
        .overlay(alignment: .bottom) {
            HStack {
                pill("Before", fill: Color(red: 0.42, green: 0.48, blue: 0.56))
                Spacer()
                pill("After", fill: Theme.Darkroom.paperInk)
            }
            .padding(Theme.Spacing.md)
        }
        .clipped()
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
