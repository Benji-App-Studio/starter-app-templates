import SwiftUI

/// "P 31  C 0  F 4" in the gram face: protein, carbs and fat in grams, spaced like label columns.
struct GramsLine: View {
    let protein: Double
    let carbs: Double
    let fat: Double

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text("P \(Int(protein.rounded()))")
            Text("C \(Int(carbs.rounded()))")
            Text("F \(Int(fat.rounded()))")
        }
        .font(Theme.Typeface.gramsSmall)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Protein \(Int(protein.rounded())) grams, carbs \(Int(carbs.rounded())) grams, fat \(Int(fat.rounded())) grams")
    }
}
