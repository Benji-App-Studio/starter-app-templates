import SwiftUI

/// Step 3: who shows the moves and talks you through them. Both partners stand side by side, whole;
/// the chosen one is larger and in full color.
struct PartnerStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var artHeight: CGFloat { typeSize.isAccessibilitySize ? 200 : 300 }

    var body: some View {
        StepScroll(title: "Who do you want to train with?") {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Partner.allCases) { partner in
                    let isChosen = model.partner == partner
                    Button { select(partner) } label: {
                        // The art is a square with wide empty sides, so the two squares overlap.
                        PartnerArt(partner: partner, pose: "ready", stage: false)
                            .frame(width: artHeight, height: artHeight)
                            .frame(minWidth: 0, maxWidth: .infinity)
                            .scaleEffect(isChosen ? 1 : 0.8, anchor: .bottom)
                            .opacity(isChosen ? 1 : 0.45)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(partner.name)
                    .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
                }
            }

            VStack(spacing: Theme.Spacing.xs) {
                Text(model.partner.name)
                    .font(Theme.Typeface.question)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                Text(model.partner.intro)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44, alignment: .top)
                    .contentTransition(.opacity)
            }
            .animation(Motion.quick, value: model.partner)
        }
        .sensoryFeedback(.selection, trigger: model.partner)
    }

    private func select(_ partner: Partner) {
        withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) { model.partner = partner }
    }
}
