import SwiftUI

/// Paywall page three: "How does your free trial work?" with a photo on top and today, the
/// reminder day and the first charge on a timeline.
struct PaywallTimelinePage: View {
    let trialDays: Int
    let trialLine: String
    let onContinue: () -> Void
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                // Full bleed under the status bar, fading into the page with the title on it.
                Image("Course6")
                    .resizable()
                    .scaledToFill()
                    .frame(height: Theme.Size.courseArt * 1.6)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .overlay {
                        LinearGradient(colors: [Theme.background.opacity(0.35), .clear, Theme.background],
                                       startPoint: .top, endPoint: .bottom)
                    }
                    .padding(.horizontal, -Theme.Spacing.gutter)
                    .padding(.bottom, -Theme.Spacing.section * 2.5)
                    .accessibilityHidden(true)
                Text(PaywallConfig.timelineTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    row(symbol: "lock.open.fill", color: Theme.accent, title: "Today",
                        detail: "Get unlimited access to every tuning, course and chord game.", isLast: false)
                    row(symbol: "bell.fill", color: Theme.violet, title: "In \(max(1, trialDays - 1)) days",
                        detail: "It's still free! We'll remind you that your trial ends tomorrow.", isLast: false)
                    row(symbol: "star.fill", color: Theme.gold, title: "In \(trialDays) days",
                        detail: "You won't be charged before. Cancel any time until then.", isLast: true)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(.container, edges: .top)
        .topScrim()
        .overlay(alignment: .topLeading) {
            CloseButton(action: onClose)
                .background(Theme.background.opacity(0.6), in: .circle)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityIdentifier("paywall-close")
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TrialFooter(trialLine: trialLine, onContinue: onContinue)
        }
    }

    private func row(symbol: String, color: Color, title: String, detail: String, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(Theme.Typeface.callout.weight(.bold))
                    .foregroundStyle(Theme.background)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(color, in: .circle)
                if !isLast {
                    Rectangle()
                        .fill(LinearGradient(colors: [color, Theme.track], startPoint: .top, endPoint: .bottom))
                        .frame(width: Theme.Stroke.dial)
                        .frame(minHeight: Theme.Spacing.lg)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : Theme.Spacing.lg)
        }
        .accessibilityElement(children: .combine)
    }
}
