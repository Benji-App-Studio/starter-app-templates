import SwiftUI

/// A quiz question with two big round answers and an optional "I'm not sure" link. The question
/// and a Posy scene sit on a tinted band that runs up behind the header to the top of the screen.
/// Tapping an answer moves on straight away; the previous answer shows selected on Back.
/// At the largest text sizes, where the band can't hold the question, the step scrolls below the
/// header instead.
struct YesNoStep: View {
    let title: String
    var subtitle: String?
    let pose: MascotPose
    let backdrop: Color
    let allowsNotSure: Bool
    let selected: String?
    let onAnswer: (String) -> Void

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: 0) {
                band(artSize: nil)
                    .frame(maxHeight: .infinity)
                answers
            }
            // The scroll view clips at the header, so scrolled text never runs under Back, the
            // progress bar or Skip. A fixed strip of the band colour fills behind the header.
            ScrollView {
                VStack(spacing: 0) {
                    band(artSize: Theme.Size.stepArt)
                    answers
                }
            }
            .clipped()
            .background(alignment: .top) {
                backdrop
                    .frame(height: Theme.Size.backdropReach)
                    .offset(y: -Theme.Size.backdropReach)
            }
        }
    }

    /// The tinted top: question, then the scene filling what's left. `artSize` fixes the scene's
    /// size in the scrolling layout; in the fitted layout it shrinks to the room it has.
    private func band(artSize: CGFloat?) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            StepTitle(title: title, subtitle: subtitle)
            Image(decorative: pose.assetName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: artSize ?? Theme.Size.sceneArt, maxHeight: artSize ?? Theme.Size.sceneArt)
                .frame(maxHeight: artSize == nil ? .infinity : nil)
                .layoutPriority(-1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(alignment: .bottom) {
            UnevenRoundedRectangle(
                bottomLeadingRadius: Theme.Radius.band,
                bottomTrailingRadius: Theme.Radius.band
            )
            .fill(backdrop)
            .padding(.top, -Theme.Size.backdropReach)
        }
    }

    private var answers: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.lg) {
                RoundAnswer(title: "Yes", isSelected: selected == "yes") { onAnswer("yes") }
                RoundAnswer(title: "No", isSelected: selected == "no") { onAnswer("no") }
            }
            if allowsNotSure {
                Button("I'm not sure") { onAnswer("unsure") }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .underline()
                    .foregroundStyle(selected == "unsure" ? Theme.accent : Theme.violet)
                    .frame(minHeight: Theme.Size.tapTarget)
            } else {
                Color.clear.frame(height: Theme.Size.tapTarget)
            }
        }
        .padding(.top, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.lg)
    }
}
