import SwiftUI

/// Simple arithmetic, not a claim: a steady pace adds up.
struct StatStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void

    private var noun: String { model.answer("goal") == "languages" ? "words" : "terms" }

    var body: some View {
        OnboardingPage(title: "Small steps add up",
                       message: "Twenty new cards a day is about ten minutes. Here's where that pace gets you.") {
            EmptyView()
        } content: {
            VStack(spacing: Theme.Spacing.sm) {
                row(period: "1 week", count: 140)
                row(period: "1 month", count: 600)
                row(period: "3 months", count: 1_800)
            }
            Text("New \(noun) met at 20 a day. Reviews keep them from fading.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        } footer: {
            PrimaryButton(title: "Continue", action: next)
        }
    }

    private func row(period: String, count: Int) -> some View {
        HStack {
            Text(period).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            Spacer()
            Text("\(count.formatted()) \(noun)")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.accent)
                .monospacedDigit()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 64)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
