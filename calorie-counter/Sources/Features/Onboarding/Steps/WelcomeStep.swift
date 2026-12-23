import SwiftUI

/// First screen: name, promise and Berry among scattered food, one Start button.
struct WelcomeStep: View {
    let context: QuizContext
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?
    @State private var floats = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        QuizPage(alignment: .leading) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(AppConfig.name)
                    .font(.system(.largeTitle, design: .rounded).weight(.heavy))
                    .foregroundStyle(Theme.ink)
                Text("Personal nutrition for every motivation")
                    .font(Theme.Typeface.lead)
                    .foregroundStyle(Theme.body)
            }
            .padding(.top, Theme.Spacing.xl)
            // Food drifts around the middle; Berry waits on the Start button below.
            ZStack {
                Art("spot-fruit-mix", height: 120)
                    .offset(x: -90, y: floats ? -70 : -58)
                Art("spot-sunflower", height: 96)
                    .offset(x: 110, y: floats ? 46 : 58)
                Art("spot-breakfast", height: 104)
                    .offset(x: -70, y: floats ? 96 : 84)
                Art("spot-carrot-rice", height: 84)
                    .offset(x: 100, y: floats ? -96 : -84)
            }
            .frame(maxWidth: .infinity, minHeight: 300)
            .accessibilityHidden(true)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { floats = true }
            }
        } bar: {
            VStack(spacing: Theme.Spacing.sm) {
                Art("berry-wave", height: 130)
                    .breathing()
                    .padding(.bottom, -Theme.Spacing.sm)
                    .accessibilityHidden(true)
                Button("Start", action: context.next)
                    .buttonStyle(.primary)
                    .frame(maxWidth: 200)
                HStack(spacing: Theme.Spacing.xs) {
                    Text("Already subscribed?")
                        .foregroundStyle(Theme.body)
                    Button(store.isWorking ? "Restoring…" : "Restore") {
                        Task { notice = await store.restore() }
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.target)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.tile))
                    .disabled(store.isWorking)
                }
                .font(Theme.Typeface.callout)
            }
            .padding(.vertical, Theme.Spacing.xs)
        }
        .noticeAlert($notice)
    }
}
