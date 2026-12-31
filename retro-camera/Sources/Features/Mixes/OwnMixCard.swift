import SwiftUI

/// A saved mix: tap to use it, hold to delete it. The question comes from the card, and the card slips
/// off the page before the others close up.
struct OwnMixCard: View {
    let name: String
    let line: String
    let scene: String
    let recipe: EditRecipe
    let onUse: () -> Void
    let onDelete: () -> Void

    @State private var asks = false
    @State private var isDropped = false

    var body: some View {
        MixCard(name: name, line: line, scene: scene, recipe: recipe, isPick: false, isLocked: false,
                width: nil, action: onUse)
            .contextMenu {
                Button("Delete mix", systemImage: "trash", role: .destructive) { asks = true }
            }
            .confirmationDialog("Delete this mix?", isPresented: $asks, titleVisibility: .visible) {
                Button("Delete \(name)", role: .destructive) {
                    Task {
                        await Motion.play(Motion.drop) { isDropped = true }
                        onDelete()
                    }
                }
            } message: {
                Text("Prints made with it stay as they are.")
            }
            .modifier(Drop(isDropped: isDropped))
            .transition(.identity)
    }
}
