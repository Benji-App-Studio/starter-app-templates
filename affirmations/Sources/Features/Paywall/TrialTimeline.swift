import SwiftUI

/// The trial explained as four moments on a marigold bar that fades out at the bottom.
struct TrialTimeline: View {
    let steps: [TimelineStep]

    private let barWidth: CGFloat = 32

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            ForEach(steps) { step in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    Image(systemName: step.symbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: barWidth, height: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                            .strikethrough(step.isDone, color: Theme.ink)
                        Text(step.detail)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .leading) {
            Capsule()
                .fill(LinearGradient(
                    stops: [.init(color: Theme.accent, location: 0), .init(color: Theme.accent, location: 0.78), .init(color: Theme.accent.opacity(0), location: 1)],
                    startPoint: .top, endPoint: .bottom
                ))
                .frame(width: barWidth)
                .padding(.bottom, -Theme.Spacing.xl)
        }
        .padding(Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xl)
        .background(Theme.surface.opacity(0.75), in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
