import SwiftUI

/// Which cards Home shows.
struct AdjustHomeSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(HomeCard.allCases) { card in
                        HomeCardToggle(card: card)
                    }
                } footer: {
                    Text("The card at the top always shows, so an attack in progress is never hidden.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Adjust home screen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
