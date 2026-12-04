import SwiftUI

/// Settings › Daily goal: the quiz again, straight to its summary when it was answered before.
struct GoalSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        GoalQuizView(startsAtSummary: true) { dismiss() }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .overlay(alignment: .topLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onQuiz)
                        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Back")
                .padding(.leading, Theme.Spacing.xs)
            }
    }
}
