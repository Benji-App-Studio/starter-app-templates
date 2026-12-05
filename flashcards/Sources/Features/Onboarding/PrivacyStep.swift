import SwiftUI

struct PrivacyStep: View {
    let next: () -> Void

    private let points = [
        ("person.crop.circle.badge.xmark", "No account", "Open the app and start. No email, no password."),
        ("iphone", "Stays on your phone", "Cards and progress never leave this iPhone."),
        ("wifi.slash", "Works offline", "Study on a plane or underground."),
        ("square.and.arrow.up", "Yours to take", "Export any deck as a CSV file."),
    ]

    var body: some View {
        OnboardingPage(title: "0 sign-ups", message: "Your learning is private by design.") {
            Image("art-lock")
                .resizable()
                .scaledToFit()
                .frame(width: 110, height: 110)
                .accessibilityHidden(true)
        } content: {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(points, id: \.1) { point in
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        Image(systemName: point.0)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 36, height: 36)
                            .background(Theme.accentSoft, in: .rect(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(point.1).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Text(point.2).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", action: next)
        }
    }
}
