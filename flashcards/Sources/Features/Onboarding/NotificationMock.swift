import SwiftUI

/// A drawing of the iOS permission alert, with a hand pointing at Allow, so the real one that follows
/// is no surprise. Decorative: VoiceOver reads it as one line.
struct NotificationMock: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                Text("“\(AppConfig.name)” Would Like to Send You Notifications")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(Theme.Spacing.md)
                Rectangle().fill(Theme.hairline).frame(height: 1)
                HStack(spacing: 0) {
                    Text("Don't Allow")
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity)
                    Rectangle().fill(Theme.hairline).frame(width: 1)
                    Text("Allow")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                }
                .font(Theme.Typeface.callout)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: 44)
            }
            .frame(maxWidth: 260)
            // The dividers take any height they are offered; without this the card grows to fill the page.
            .fixedSize(horizontal: false, vertical: true)
            .background(Theme.surface, in: .rect(cornerRadius: 14))
            .padding(6)
            .background(Theme.accentSoft, in: .rect(cornerRadius: 20))
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: 36))
                .foregroundStyle(Theme.accent)
                .offset(x: 66)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Next, iOS asks to allow notifications. Tap Allow.")
    }
}
