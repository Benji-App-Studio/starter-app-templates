import SwiftUI

/// A bundled deck: its cover, Play, and every line with a way to keep it in a folder.
struct DeckView: View {
    let deck: AffirmationDeck
    @State private var plays = false
    @State private var toast: Toast?

    var body: some View {
        List {
            Section {
                VStack(spacing: Theme.Spacing.md) {
                    ArtImage(deck.art, height: Theme.Size.smallArt + 30)
                    Text("\(deck.lines.count) affirmations")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                    PrimaryButton(title: "Play", systemImage: "play.fill") { plays = true }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .listRowBackground(Theme.Pastel.at(deck.tint))
            }
            Section("Affirmations") {
                ForEach(deck.lines, id: \.self) { line in
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(line)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        AddToFolderMenu(text: line) { folder in
                            toast = Toast(symbol: "folder.badge.plus", message: "Added to \(folder)")
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Backdrop())
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .toast($toast)
        .fullScreenCover(isPresented: $plays) {
            AffirmationPlayer(title: deck.title, items: PlayerItem.deck(deck))
        }
    }
}
