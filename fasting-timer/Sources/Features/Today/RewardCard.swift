import SwiftUI

/// "YOUR REWARD": the one-time offer with its countdown, while it lasts.
struct RewardCard: View {
    let deadline: Date
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side normally; the mascot above the text at accessibility sizes.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        Button(action: action) {
            layout {
                Mascot(pose: .gift, size: Theme.Size.smallArt)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("YOUR REWARD").font(Theme.Typeface.badge).foregroundStyle(Theme.onApricot)
                    Text("Claim your discount").font(Theme.Typeface.headline).foregroundStyle(Theme.onApricot)
                    OfferCountdown(deadline: deadline, compact: true)
                        .foregroundStyle(Theme.onApricot)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Theme.onApricot)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.md)
            .background(Theme.apricot, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }
}
