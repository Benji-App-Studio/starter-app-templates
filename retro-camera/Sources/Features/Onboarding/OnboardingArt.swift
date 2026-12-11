import SwiftUI

/// The picture for each onboarding step, drawn from our own camera art and sample photos, with
/// the films rendered live by the engine.
struct OnboardingArt: View {
    let step: OnboardingStep
    let isTried: Bool

    var body: some View {
        switch step {
        case .simple:
            ZStack {
                PrintCard(sample: "sample-seaside", recipe: EditRecipe(presetID: "tidewater400", frame: .border, crop: .fourFive))
                    .frame(width: 190)
                    .rotationEffect(.degrees(-8))
                    .offset(x: -56, y: -24)
                PrintCard(sample: "sample-flowers", recipe: EditRecipe(presetID: "peach160", frame: .border, crop: .fourFive))
                    .frame(width: 190)
                    .rotationEffect(.degrees(6))
                    .offset(x: 60, y: -6)
                Image("camera-pocket")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 230)
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 8)
                    .offset(y: 110)
            }
            .accessibilityHidden(true)
        case .films:
            Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                GridRow {
                    FilmTile(sample: "sample-window", presetID: "honey200")
                    FilmTile(sample: "sample-window", presetID: "tidewater400")
                }
                GridRow {
                    FilmTile(sample: "sample-window", presetID: "ash400")
                    FilmTile(sample: "sample-window", presetID: "faded98")
                }
            }
            .frame(maxWidth: 320)
            .accessibilityHidden(true)
        case .cameras:
            VStack(spacing: Theme.Spacing.lg) {
                HStack(spacing: Theme.Spacing.md) {
                    ForEach([CameraBody.ranger, .instant]) { body in
                        Image(body.imageName).resizable().scaledToFit().frame(height: 120)
                    }
                }
                HStack(spacing: Theme.Spacing.md) {
                    ForEach([CameraBody.pocket, .twin]) { body in
                        Image(body.imageName).resizable().scaledToFit().frame(height: 120)
                    }
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.card))
            .accessibilityHidden(true)
        case .collage:
            CollagePreview()
                .rotationEffect(.degrees(-3))
                .accessibilityHidden(true)
        case .tryFilm, .tryFrame, .tryPocket:
            BeforeAfter(sample: step.sample, before: step.beforeRecipe, after: step.recipe, showsAfter: isTried)
        }
    }
}

private struct PrintCard: View {
    let sample: String
    let recipe: EditRecipe
    @State private var source: SourceImage?

    var body: some View {
        RenderedPhoto(source: source, recipe: recipe, maxPixel: 600, contentMode: .fit)
            .aspectRatio(recipe.frame == .border ? 0.81 : 0.8, contentMode: .fit)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 6)
            .task { source = SampleLibrary.source(sample) }
    }
}

private struct FilmTile: View {
    let sample: String
    let presetID: String
    @State private var source: SourceImage?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            RenderedPhoto(source: source, recipe: EditRecipe(presetID: presetID, crop: .square), maxPixel: 400)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: Theme.Radius.print))
            Text(FilmCatalog.preset(presetID).name)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
        }
        .task { source = SampleLibrary.source(sample) }
    }
}

private struct CollagePreview: View {
    @State private var images: [Int: UIImage] = [:]

    var body: some View {
        GeometryReader { proxy in
            // Leave room so the tilted sheet's corners and shadow stay inside the art area.
            let width = min(proxy.size.width * 0.92, (proxy.size.height - Theme.Spacing.xl) * CollageLayout.aspect)
            CollageCanvas(layout: .trio, images: images, paper: .cream, caption: "Summer, mostly",
                          size: CGSize(width: width, height: width / CollageLayout.aspect))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .task {
            for (index, name) in ["sample-beach", "sample-rooftop", "sample-dog"].enumerated() {
                guard let source = SampleLibrary.source(name),
                      let image = await FilmEngine.shared.render(source, recipe: EditRecipe(presetID: "honey200"), maxPixel: 700)
                else { continue }
                images[index] = UIImage(cgImage: image.cgImage)
            }
        }
    }
}

/// One photo before and after a recipe. The after fades in over the before, like a print developing.
struct BeforeAfter: View {
    let sample: String
    let before: EditRecipe
    let after: EditRecipe
    let showsAfter: Bool

    @State private var source: SourceImage?
    @State private var peeking = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            labelled(RenderedPhoto(source: source, recipe: before, maxPixel: 1000, contentMode: .fit, takesPrintShape: true),
                     showsAfter && !peeking ? nil : "Original")
            if showsAfter && !peeking {
                labelled(RenderedPhoto(source: source, recipe: after, maxPixel: 1000, contentMode: .fit, takesPrintShape: true),
                         FilmCatalog.preset(after.presetID).name)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? Motion.quick : Motion.develop, value: showsAfter)
        .animation(Motion.quick, value: peeking)
        .contentShape(.rect)
        .onLongPressGesture(minimumDuration: 0.12, perform: {}, onPressingChanged: { peeking = showsAfter && $0 })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(showsAfter ? "Photo with \(FilmCatalog.preset(after.presetID).name)" : "Original photo")
        .task { source = SampleLibrary.source(sample) }
    }

    private func labelled(_ photo: RenderedPhoto, _ label: String?) -> some View {
        photo
            .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
            .overlay(alignment: .topLeading) {
                if let label {
                    labelChip(label)
                }
            }
    }

    private func labelChip(_ label: String) -> some View {
        Text(label)
            .font(Theme.Typeface.label)
            .foregroundStyle(.white)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(.black.opacity(0.5), in: .capsule)
            .padding(Theme.Spacing.sm)
    }
}
