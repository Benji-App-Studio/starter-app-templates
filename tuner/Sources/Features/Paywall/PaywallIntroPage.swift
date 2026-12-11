import SwiftUI

/// Paywall page one: "We want you to try Tonic for free." over a phone showing the tuner in tune.
struct PaywallIntroPage: View {
    let trialLine: String
    let onContinue: () -> Void
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                HStack {
                    CloseButton(action: onClose)
                        .accessibilityIdentifier("paywall-close")
                    Spacer()
                }
                Text(PaywallConfig.introTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                phone
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TrialFooter(trialLine: trialLine, onContinue: onContinue)
        }
    }

    /// A phone outline with the dial and headstock inside, as a picture of what is unlocked.
    private var phone: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Capsule()
                .fill(Theme.background)
                .frame(width: Theme.Size.thumb * 1.4, height: Theme.Spacing.md)
            Text("ALL TUNED")
                .font(Theme.Typeface.overline)
                .foregroundStyle(Theme.success)
            TunerDial(cents: 0, hasSignal: true, isInTune: true, noteName: "E", octave: 2, compact: true)
                .dynamicTypeSize(...DynamicTypeSize.large)
            Image("HeadstockGuitar6")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.headstockHeight * 0.45)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: Theme.Size.headstockHeight * 0.85)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card * 1.6))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card * 1.6)
                .stroke(Theme.accent.opacity(0.6), lineWidth: Theme.Stroke.dial)
        }
        .neonGlow(Theme.accent)
        .accessibilityHidden(true)
    }
}
