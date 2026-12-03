import SwiftUI

/// Feature page: a card of everyday categories with their monthly amounts.
struct BudgetTourStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                StepTitle(text: "Budget effortlessly for every category")
                VStack(spacing: 0) {
                    ForEach(Array(OnboardingConfig.tourBudget.enumerated()), id: \.offset) { index, row in
                        if index > 0 { DashedRule() }
                        HStack(spacing: Theme.Spacing.sm) {
                            CategoryDisc(symbol: symbol(for: row.0), colorIndex: row.2, size: 28)
                            Text(row.0)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(model.money(row.1))
                                    .font(Theme.Typeface.callout.monospacedDigit())
                                    .foregroundStyle(Theme.ink)
                                Capsule()
                                    .fill(Theme.color(row.2))
                                    .frame(width: 44, height: 2)
                                    .accessibilityHidden(true)
                            }
                        }
                        .frame(minHeight: Theme.Size.row)
                    }
                }
                .paperCard(padding: Theme.Spacing.md)
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private func symbol(for name: String) -> String {
        DefaultCategories.all.first { $0.name == name }?.symbol ?? "tag"
    }
}
