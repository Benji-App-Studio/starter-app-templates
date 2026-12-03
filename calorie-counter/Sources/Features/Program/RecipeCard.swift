import SwiftUI

/// A recipe photo with its title over a dark fade, then calories and prep time.
struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(spacing: 0) {
            Image(recipe.image)
                .resizable()
                .scaledToFill()
                .frame(height: 170)
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    Text(recipe.name)
                        .font(Theme.Typeface.displaySmall)
                        .foregroundStyle(.white)
                        .padding(Theme.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom))
                }
                .accessibilityHidden(true)
            HStack {
                Text("\(recipe.calories) Cal")
                    .font(Theme.Typeface.headline)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(recipe.minutes) min").font(Theme.Typeface.headline)
                    Text("of preparation").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(Theme.card)
        }
        .clipShape(.rect(cornerRadius: Theme.Radius.panel))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(recipe.name), \(recipe.calories) calories, \(recipe.minutes) minutes")
    }
}
