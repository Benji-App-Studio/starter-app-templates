import StoreKit
import SwiftUI

/// "More": the PRO card, inviting friends, and the way to Settings, the feature list and the F.A.Q.
struct MoreView: View {
    let open: (MoreRoute) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                if model.entitled {
                    HStack(spacing: Theme.Spacing.sm) {
                        Mascot(pose: .trophy, size: Theme.Size.avatar)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("\(AppConfig.name) PRO is active")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text("Thank you for supporting the app.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer(minLength: 0)
                    }
                    .card(fill: Theme.forestSoft)
                } else {
                    ProPromoCard()
                }
                ShareLink(item: OnboardingConfig.inviteMessage) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Mascot(pose: .party, size: Theme.Size.avatar)
                        Text("Invite friends and read together")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: Theme.Spacing.xs)
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(Theme.onAccent)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(PressStyle())

                VStack(spacing: 0) {
                    row("Settings", symbol: "gearshape") { open(.settings) }
                    row("Rate App", symbol: "star") { requestReview() }
                    row("Contact Us", symbol: "envelope") {
                        if let url = AppConfig.contactURL { openURL(url) }
                    }
                    row("\(AppConfig.name) Pro Features", symbol: "sparkles") { open(.features) }
                    row("F.A.Q", symbol: "questionmark.circle", isLast: true) { open(.faq) }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("More")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: String, symbol: String, isLast: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.icon)
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .frame(minHeight: Theme.Size.primaryButton)
            .contentShape(.rect)
            .overlay(alignment: .bottom) {
                if !isLast { Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline) }
            }
        }
        .buttonStyle(PressStyle())
    }
}
