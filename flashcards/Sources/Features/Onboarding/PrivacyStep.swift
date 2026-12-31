import SwiftUI

struct PrivacyStep: View {
    /// The icon column grows with the text so every point keeps one text edge.
    @ScaledMetric(relativeTo: .callout) private var iconColumn: CGFloat = 26

    private let points = [
        ("person.crop.circle.badge.xmark", "No account, no email, no password"),
        ("iphone", "Cards and progress stay on this iPhone"),
        ("wifi.slash", "Works on a plane and underground"),
        ("square.and.arrow.up", "Take any deck out as a CSV file"),
    ]

    var body: some View {
        OnboardingPage(title: "Your cards are yours") {
            VStack(spacing: Theme.Spacing.xl) {
                Image("art-lock")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(points, id: \.1) { point in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Image(systemName: point.0)
                                .foregroundStyle(Theme.accent)
                                .frame(width: iconColumn)
                                .accessibilityHidden(true)
                            Text(point.1).foregroundStyle(Theme.ink)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
            }
        }
    }
}
