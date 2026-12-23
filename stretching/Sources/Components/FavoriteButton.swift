import SwiftData
import SwiftUI

/// The heart on a class. Saved on the phone; hearted classes show at the top of Classes.
struct FavoriteButton: View {
    let classID: String
    var tint: Color = Theme.accent
    @Environment(\.modelContext) private var context
    @Query private var favorites: [FavoriteClass]

    init(classID: String, tint: Color = Theme.accent) {
        self.classID = classID
        self.tint = tint
        _favorites = Query(filter: #Predicate<FavoriteClass> { $0.classID == classID })
    }

    private var isFavorite: Bool { !favorites.isEmpty }

    var body: some View {
        Button {
            if isFavorite {
                favorites.forEach(context.delete)
            } else {
                context.insert(FavoriteClass(classID: classID))
            }
            try? context.save()
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
        .sensoryFeedback(.selection, trigger: isFavorite)
    }
}
