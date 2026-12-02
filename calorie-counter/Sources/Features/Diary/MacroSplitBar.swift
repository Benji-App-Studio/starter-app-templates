import SwiftUI

/// Where a food's calories come from: protein, carbs and fat as three flat segments, sized by
/// energy (4, 4 and 9 kcal per gram). Draws nothing for a food with no macros.
struct MacroSplitBar: View {
    let protein: Double
    let carbs: Double
    let fat: Double

    private var parts: [(Color, Double)] {
        [(Theme.protein, protein * 4), (Theme.carbs, carbs * 4), (Theme.fat, fat * 9)]
    }

    var body: some View {
        let shown = parts.filter { $0.1 > 0 }
        let total = shown.reduce(0) { $0 + $1.1 }
        // One point of paper between segments, taken out of the width so the bar keeps its length.
        let available = Theme.Size.splitBarWidth - CGFloat(max(shown.count - 1, 0))
        if total > 0 {
            HStack(spacing: 1) {
                ForEach(Array(shown.enumerated()), id: \.offset) { _, part in
                    Rectangle()
                        .fill(part.0)
                        .frame(width: available * part.1 / total)
                }
            }
            .frame(width: Theme.Size.splitBarWidth, height: Theme.Size.splitBar, alignment: .leading)
            .accessibilityHidden(true)
        }
    }
}
