import SwiftUI

/// The first page: what the app does in one sentence, Start, and the links a store asks for.
struct WelcomePage: View {
    let onStart: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Text("One donut a day")
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("It is as big as your day. Each meal you log takes a bite. What is left is yours.")
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.body)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            Button("Make my donut", action: onStart).buttonStyle(.primary)
            Button(store.isRestoring ? "Restoring…" : "I have Premium already") {
                Task { notice = await store.restore() }
            }
            .font(Theme.Typeface.calloutStrong)
            .foregroundStyle(Theme.ink)
            .frame(minHeight: Theme.Size.target)
            .disabled(store.isWorking)
            LegalLine(lead: "By starting you accept the")
        }
        .noticeAlert($notice)
    }
}
