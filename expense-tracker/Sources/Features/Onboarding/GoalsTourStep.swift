import SwiftUI

/// Feature page: two savings goals and a loan, each as a dashed card with a tick bar.
struct GoalsTourStep: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                StepTitle(text: "It can help you track both debt and savings")
                GoalTourCard(name: "Vacation", symbol: "airplane", colorIndex: 5, value: 1500, start: 0, goal: 5000)
                GoalTourCard(name: "Emergency Fund", symbol: "cross.case", colorIndex: 0, value: 7000, start: 0, goal: 10000)
                GoalTourCard(name: "Home Loan", symbol: "house", colorIndex: 3, value: -20000, start: -60000, goal: 0)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}
