import SwiftUI

/// Rally's hearts rule, in plain words.
struct HeartsRuleSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let rules: [(String, String)] = [
        ("heart.fill", "You get three hearts at the start of every month."),
        ("calendar.badge.exclamationmark", "A workout day that passes without a workout costs one heart. Rest days never cost anything."),
        ("flame.fill", "Your streak counts the days you worked out. Spending a heart keeps it alive."),
        ("arrow.counterclockwise", "Missing a workout day with no hearts left resets the streak to zero, and your hearts refill."),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ForEach(rules, id: \.1) { symbol, text in
                        Label {
                            Text(text).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: symbol).foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("How hearts work")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
