import SwiftUI

/// Berry's plant grows with the days in a row. It shows what comes next, and never what was lost.
struct PlantCard: View {
    let streak: Int

    /// Days in a row at which the plant looks different.
    private static let steps = [0, 1, 3, 7, 14]
    private var stage: Int { Self.steps.lastIndex { streak >= $0 } ?? 0 }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Art("plant-\(stage + 1)", height: 96).frame(width: 84, height: 96, alignment: .bottom)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(streak == 0 ? "A seed is in the pot" : "\(streak.counted("day")) in a row")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(next).font(Theme.Typeface.callout).foregroundStyle(Theme.body)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var next: String {
        guard stage + 1 < Self.steps.count else { return "Your plant has strawberries. One food a day keeps it like this." }
        if streak == 0 { return "Log one food today and it starts to grow." }
        return "It grows again in \((Self.steps[stage + 1] - streak).counted("day")). One food a day is enough."
    }
}
