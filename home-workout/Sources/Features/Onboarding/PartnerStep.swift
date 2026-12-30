import SwiftUI

/// Step 3: who shows the moves and talks you through them. Both partners stand side by side, whole;
/// the chosen one is larger, in full color, and waves. A button lets you hear the voice first.
struct PartnerStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var coach: Coach?
    @State private var samples = 0

    /// On a small phone the partners give way to the words and the button under them.
    private func artHeight(in height: CGFloat) -> CGFloat {
        typeSize.isAccessibilitySize ? 200 : min(300, height * 0.46)
    }

    var body: some View {
        GeometryReader { proxy in
            step(artHeight: artHeight(in: proxy.size.height))
        }
        .sensoryFeedback(.selection, trigger: model.partner)
        .onDisappear { coach?.stop() }
    }

    private func step(artHeight: CGFloat) -> some View {
        StepScroll(title: "Who do you want to train with?") {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Partner.allCases) { partner in
                    let isChosen = model.partner == partner
                    Button { select(partner) } label: {
                        // The art is a square with wide empty sides, so the two squares overlap.
                        PartnerMotion(partner: partner, pose: "ready", isPlaying: isChosen)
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
                hearButton
            }
            .animation(Motion.quick, value: model.partner)
        }
    }

    private var hearButton: some View {
        Button(action: playSample) {
            Label("Hear \(model.partner.name)", systemImage: "speaker.wave.2.fill")
                .symbolEffect(.variableColor.iterative, value: samples)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .contentTransition(.opacity)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.accentSoft, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .padding(.top, Theme.Spacing.xs)
        .accessibilityHint("Plays a short sample of the voice")
    }

    private func playSample() {
        coach?.stop()
        let voice = Coach(partner: model.partner)
        coach = voice
        voice.say([.hello(model.partner)])
        samples += 1
    }

    private func select(_ partner: Partner) {
        // The voice belongs to the partner who was chosen when it started.
        coach?.stop()
        withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) { model.partner = partner }
    }
}
