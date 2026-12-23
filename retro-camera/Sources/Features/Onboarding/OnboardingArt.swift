import SwiftUI

/// What sits behind an onboarding step, edge to edge: a scene photo developed in a film, or the
/// darkroom with composed art on it. The try steps develop the photo in place when tried.
struct OnboardingBackdrop: View {
    let step: OnboardingStep
    let isTried: Bool
    /// True while the person holds the photo to see it before the film.
    let isPeeking: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var showsAfter: Bool { isTried && !isPeeking }

    var body: some View {
        ZStack {
            Theme.Darkroom.background
            if let scene = step.scene {
                ScenePhoto(name: scene, recipe: step.sceneRecipe)
                if step.tryLabel != nil && step != .tryFrame {
                    ScenePhoto(name: scene, recipe: step.triedRecipe)
                        .opacity(showsAfter ? 1 : 0)
                }
                if step == .tryFrame {
                    // Once tried, the print sits alone on the darkroom table.
                    Theme.Darkroom.background.opacity(showsAfter ? 0.82 : 0)
                }
                if step == .cameras {
                    // The viewfinder card is the subject; the street stays behind it, dimmed.
                    Color.black.opacity(0.45)
                }
            }
            // Keeps the white title and line readable on any photo.
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.32),
                    .init(color: .black.opacity(0.62), location: 0.6),
                    .init(color: .black.opacity(0.92), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
        .animation(reduceMotion ? Motion.quick : Motion.develop, value: showsAfter)
    }
}

/// The composed picture for the steps that have one, drawn at a fixed size and fitted into the
/// space above the text.
struct OnboardingArt: View {
    let step: OnboardingStep
    let isTried: Bool
    let isPeeking: Bool

    var body: some View {
        // Pictures only: the title and line under them say what each step shows.
        Group { art }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var art: some View {
        switch step {
        case .films:
            FittedArt(size: CGSize(width: 340, height: 430)) { FilmSpread() }
        case .cameras:
            FittedArt(size: CGSize(width: 300, height: 440)) { ViewfinderCard() }
        case .collage:
            FittedArt(size: CGSize(width: 330, height: 430)) { CollageBoard() }
        case .tryFrame:
            FittedArt(size: CGSize(width: 300, height: 380)) {
                ZStack {
                    SnapPrint(scene: "scene-picnic", recipe: step.triedRecipe, caption: "Saturday picnic", width: 260)
                        .rotationEffect(.degrees(-3))
                    Sticker(kind: .tapeCream, width: 110, angle: -6)
                        .offset(y: -168)
                }
            }
            .opacity(isTried && !isPeeking ? 1 : 0)
        case .simple, .tryFilm, .tryPocket:
            Color.clear
        }
    }
}

/// Four prints of our scenes, each in a different film, dropped on the darkroom table.
private struct FilmSpread: View {
    var body: some View {
        ZStack {
            // Four prints in a loose two by two, far enough apart that no caption is covered.
            snap("scene-coast", "honey200", angle: -6, x: -80, y: -98)
            snap("scene-bike", "tidewater400", angle: 5, x: 80, y: -90)
            snap("scene-party", "pocketflash", angle: 4, x: -80, y: 100)
            snap("scene-window", "faded98", angle: -5, x: 80, y: 108)
            Sticker(kind: .star, width: 50, angle: 12)
                .offset(x: 140, y: -186)
            Sticker(kind: .tapeCream, width: 70, angle: -28)
                .offset(x: -132, y: 6)
        }
    }

    private func snap(_ scene: String, _ film: String, angle: Double, x: CGFloat, y: CGFloat, width: CGFloat = 148) -> some View {
        SnapPrint(scene: scene, recipe: EditRecipe(presetID: film, crop: .square),
                  caption: FilmCatalog.preset(film).name, width: width - 8)
            .rotationEffect(.degrees(angle))
            .offset(x: x, y: y)
    }
}

/// A camera screen in miniature: frames left, the viewfinder, the shutter and the camera body.
private struct ViewfinderCard: View {
    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "bolt.fill")
                    .accessibilityHidden(true)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.Darkroom.accent)
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("24")
                        .font(.system(size: 17, weight: .semibold).monospacedDigit())
                    Text("left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.Darkroom.secondary)
                }
                .foregroundStyle(Theme.Darkroom.ink)
            }
            .frame(height: 22)
            ScenePhoto(name: "scene-bike", recipe: EditRecipe(presetID: "pocketflash"), maxPixel: 800)
                .frame(width: 268, height: 286)
                .clipShape(.rect(cornerRadius: Theme.Radius.print))
            HStack {
                ScenePhoto(name: "scene-window", recipe: EditRecipe(presetID: "honey200"), maxPixel: 200)
                    .frame(width: 44, height: 44)
                    .clipShape(.rect(cornerRadius: 6))
                Spacer()
                ZStack {
                    Circle().strokeBorder(Theme.Darkroom.paper, lineWidth: 3)
                    Circle().fill(Theme.Darkroom.paper).padding(7)
                }
                .frame(width: 64, height: 64)
                Spacer()
                Image(decorative: "camera-pocket")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 44)
            }
        }
        .padding(16)
        .frame(width: 300)
        .background(Theme.Darkroom.panel, in: .rect(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(.white.opacity(0.08)))
        .shadow(color: .black.opacity(0.4), radius: 20, y: 10)
        .accessibilityHidden(true)
    }
}

/// A finished collage on the table, held down with tape, with a star and a stamp beside it.
private struct CollageBoard: View {
    @State private var images: [Int: UIImage] = [:]

    var body: some View {
        let width: CGFloat = 270
        ZStack {
            CollageCanvas(layout: .trio, images: images, paper: .cream, caption: "Summer, mostly",
                          size: CGSize(width: width, height: width / CollageLayout.aspect))
                .shadow(color: .black.opacity(0.35), radius: 14, y: 8)
                .rotationEffect(.degrees(-3))
            Sticker(kind: .tapeTomato, width: 104, angle: -28)
                .offset(x: -118, y: -160)
            Sticker(kind: .tapeCream, width: 100, angle: 24)
                .offset(x: 120, y: -164)
            Sticker(kind: .stamp, width: 70, angle: -8)
                .offset(x: -128, y: 150)
            Sticker(kind: .star, width: 56, angle: 14)
                .offset(x: 132, y: 160)
        }
        .accessibilityHidden(true)
        .task {
            for (index, name) in ["scene-coast", "scene-picnic", "scene-window"].enumerated() {
                guard let source = SampleLibrary.source(name),
                      let image = await FilmEngine.shared.render(source, recipe: EditRecipe(presetID: "honey200"), maxPixel: 700)
                else { continue }
                images[index] = UIImage(cgImage: image.cgImage)
            }
        }
    }
}
