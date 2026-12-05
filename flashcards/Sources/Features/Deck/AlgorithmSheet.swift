import SwiftUI

struct AlgorithmSheet: View {
    @Environment(\.dismiss) private var dismiss
    let deck: Deck

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    AlgorithmList(deck: deck) { dismiss() }
                    Text("Every preset uses the SM-2 method on your phone: answer \"Got it\" and the gap before the next review grows; \"Not quite\" brings the card back soon. A new preset applies from each card's next answer.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Choose learning algorithm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
        }
        .presentationDetents([.large])
    }
}
