import SwiftUI

/// A tall card with a category's art, a title and a subtitle. Tapping plays; the heart saves.
struct ArtTile: View {
    let title: String
    let subtitle: String
    let category: Category
    let favoriteID: String
    var height: CGFloat = 190
    /// Shows a small white Play pill under the subtitle (the Home routines).
    var showsPlay = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                Image(decorative: category.art)
                    .resizable()
                    .scaledToFill()
                    .frame(height: height)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .accessibilityHidden(true)
                LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    Text(subtitle)
                        .font(Theme.Typeface.label)
                        .opacity(0.85)
                    if showsPlay {
                        Label("Play", systemImage: "play.fill")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.Dusk.onLight)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(.white, in: .capsule)
                            .padding(.top, Theme.Spacing.xs)
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(.white)
                .padding(Theme.Spacing.sm)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title), \(subtitle)")
        .overlay(alignment: .topTrailing) {
            FavoriteButton(id: favoriteID)
        }
    }
}
