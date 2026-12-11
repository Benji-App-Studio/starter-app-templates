import SwiftUI

/// The trial explained as four moments on a marigold bar that fades out at the bottom.
struct TrialTimeline: View {
    let steps: [TimelineStep]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private let barWidth: CGFloat = 32

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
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
                .opacity(shown ? 1 : 0)
                .offset(y: shown || reduceMotion ? 0 : Motion.rise)
                .animation(reduceMotion ? Motion.quick : Motion.staggered(index), value: shown)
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
                .scaleEffect(y: shown || reduceMotion ? 1 : 0.15, anchor: .top)
                .opacity(shown ? 1 : 0)
                .animation(.smooth(duration: 0.3 + Motion.stagger * Double(steps.count)), value: shown)
        }
        .padding(Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xl)
        .background(Theme.surface.opacity(0.75), in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .onAppear { shown = true }
    }
}
