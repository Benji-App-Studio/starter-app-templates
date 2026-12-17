import SwiftUI

/// The promo cards at the top of the roll: collage templates and the film shelf. Swipe between
/// them; a tap opens that tab.
struct RollBanner: View {
    let openCollage: () -> Void
    let openFilms: () -> Void

    @State private var page: Int? = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: Theme.Spacing.sm) {
                    card(title: "Make a collage", line: "Six templates, ready in a minute.", action: openCollage) {
                        ZStack {
                            SnapPrint(scene: "scene-picnic", recipe: EditRecipe(presetID: "milkglass", crop: .square), width: 74)
                                .rotationEffect(.degrees(-10))
                                .offset(x: -22, y: 8)
                            SnapPrint(scene: "scene-coast", recipe: EditRecipe(presetID: "honey200", crop: .square), width: 74)
                                .rotationEffect(.degrees(8))
                                .offset(x: 26, y: -4)
                            Sticker(kind: .tapeTomato, width: 52, angle: -20)
                                .offset(x: 30, y: -48)
                        }
                    }
                    .id(0)
                    card(title: "Find your film", line: "Twelve films, each tuned by hand.", action: openFilms) {
                        ZStack {
                            SnapPrint(scene: "scene-rooftop", recipe: EditRecipe(presetID: "ash400", crop: .square), width: 74)
                                .rotationEffect(.degrees(-7))
                                .offset(x: -22, y: 4)
                            SnapPrint(scene: "scene-bike", recipe: EditRecipe(presetID: "tidewater400", crop: .square), width: 74)
                                .rotationEffect(.degrees(9))
                                .offset(x: 26, y: 0)
                            Sticker(kind: .star, width: 34, angle: 10)
                                .offset(x: 52, y: -46)
                        }
                    }
                    .id(1)
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)

            HStack(spacing: 6) {
                ForEach(0..<2, id: \.self) { index in
                    Circle()
                        .fill(Theme.ink.opacity(index == (page ?? 0) ? 0.8 : 0.2))
                        .frame(width: 6, height: 6)
                }
            }
            .accessibilityHidden(true)
        }
        .animation(Motion.quick, value: page)
    }

    private func card<Art: View>(title: String, line: String, action: @escaping () -> Void,
                                 @ViewBuilder art: () -> Art) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(.system(.title3, design: .serif, weight: .bold).italic())
                        .foregroundStyle(Theme.Darkroom.paper)
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.Darkroom.paper.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Try it now")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.Darkroom.paperInk)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, 6)
                        .background(Theme.Darkroom.paper, in: .capsule)
                        .padding(.top, Theme.Spacing.xs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                art()
                    .frame(width: 120, height: 110)
                    .dynamicTypeSize(.large)
            }
            .padding(.leading, Theme.Spacing.lg)
            .padding(.trailing, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.md)
            .frame(minHeight: 140)
            .background(Theme.Darkroom.background, in: .rect(cornerRadius: Theme.Radius.sheet))
            .containerRelativeFrame(.horizontal) { width, _ in width - Theme.Spacing.gutter * 2 }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
