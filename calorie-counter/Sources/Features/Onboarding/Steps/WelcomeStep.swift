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
            ZStack {
                Art("spot-fruit-mix", height: 110)
                    .offset(x: -110, y: floats ? -70 : -60)
                Art("spot-sunflower", height: 90)
                    .offset(x: 120, y: floats ? 40 : 50)
                Art("berry-wave", height: 220).breathing()
            }
            .frame(maxWidth: .infinity, minHeight: 300)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { floats = true }
            }
        } bar: {
            VStack(spacing: Theme.Spacing.sm) {
                Button("Start", action: context.next)
                    .buttonStyle(.primary)
                    .padding(.horizontal, Theme.Spacing.gutter)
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
