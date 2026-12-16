import SwiftUI

struct PrivacyStep: View {
    let next: () -> Void
    /// The icon column grows with the text so every point keeps one text edge.
    @ScaledMetric(relativeTo: .callout) private var iconColumn: CGFloat = 24

    private let points = [
        ("person.crop.circle.badge.xmark", "No account. No email, no password."),
        ("iphone", "Cards and progress stay on this iPhone."),
        ("wifi.slash", "Works offline, on a plane or underground."),
        ("square.and.arrow.up", "Export any deck as a CSV file."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(alignment: .leading, spacing: Theme.Spacing.lg) {
                Spacer(minLength: 0)
                Image("art-lock")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                StatementText(parts: [
                    ("0 sign-ups", true),
                    (". Your learning stays private by design", false),
                ])
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(points, id: \.1) { point in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Image(systemName: point.0)
                                .foregroundStyle(Theme.accent)
                                .frame(width: iconColumn)
                                .accessibilityHidden(true)
                            Text(point.1).foregroundStyle(Theme.ink)
                        }
                        .font(Theme.Typeface.callout)
                    }
                }
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
        .background { SoftGlow(size: 380).offset(x: 40, y: -60) }
    }
}
