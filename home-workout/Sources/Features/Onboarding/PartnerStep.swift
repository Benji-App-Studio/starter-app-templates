import SwiftUI

/// Step 3: who shows the moves and talks you through them. A swipeable stage: the chosen partner
/// stands large in the middle and the other one waits, smaller and faded, at the side.
struct PartnerStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Partner?

    var body: some View {
        StepScroll(title: "Who do you want to train with?") {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(Partner.allCases, id: \.self) { partner in
                        Button { select(partner) } label: {
                            PartnerArt(partner: partner, pose: "ready", stage: false)
                                .frame(height: typeSize.isAccessibilitySize ? 200 : 360)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal)
                        .scrollTransition(.interactive) { view, phase in
                            view
                                .scaleEffect(phase.isIdentity ? 1 : 0.7, anchor: .bottom)
                                .opacity(phase.isIdentity ? 1 : 0.45)
                                // Pull the waiting partner in toward the middle so more of them peeks in.
                                .offset(x: phase.value * -56)
                        }
                        .accessibilityLabel(partner.name)
                        .accessibilityAddTraits(model.partner == partner ? [.isButton, .isSelected] : .isButton)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $shown, anchor: .center)
            .contentMargins(.horizontal, 64, for: .scrollContent)
            .scrollIndicators(.hidden)
            .padding(.horizontal, -Theme.Spacing.gutter)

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

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(Partner.allCases) { partner in
                    Circle()
                        .fill(partner == model.partner ? Theme.accent : Theme.muted.opacity(0.35))
                        .frame(width: 7, height: 7)
                }
            }
            .accessibilityHidden(true)
        }
        .onAppear { shown = model.partner }
        .onChange(of: shown) { _, partner in
            if let partner, partner != model.partner { model.partner = partner }
        }
        .sensoryFeedback(.selection, trigger: model.partner)
    }

    private func select(_ partner: Partner) {
        withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) { shown = partner }
        model.partner = partner
    }
}
