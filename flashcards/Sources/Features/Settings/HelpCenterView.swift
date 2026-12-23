import SwiftUI

/// Answers bundled with the app, so help works offline too.
struct HelpCenterView: View {
    private let items: [(question: String, answer: String)] = [
        ("How does spaced repetition work?", "Each time you answer \"Got it\", the card waits longer before it comes back: a day, then several days, then weeks. \"Not quite\" brings it back within minutes. Reviewing right before you would forget is what makes facts stick."),
        ("What do the learning algorithms change?", "They set how fast the gaps grow. Fast review keeps gaps short for cramming, General is classic spaced repetition, Language and Medical grow more slowly with more reviews."),
        ("How do I import cards?", "Make a CSV file with the front in the first column and the back in the second, then use Import cards from the + menu on Home or from a deck's settings. Commas, semicolons and tabs all work."),
        ("Where are my cards stored?", "Only on this iPhone. There is no account and nothing is uploaded. Export a deck as CSV from its menu to keep a copy."),
        ("What does freezing a card do?", "A frozen card stays in the deck but never shows up for study until you unfreeze it."),
        ("How is my streak counted?", "Any day with at least one answered card counts. Miss a day and the streak starts again; your longest streak is kept."),
        ("How do I cancel Premium?", "Subscriptions are managed by Apple. Open Settings in this app and tap Manage subscription, or go to your Apple ID in the Settings app."),
    ]

    var body: some View {
        List {
            ForEach(items, id: \.question) { item in
                DisclosureGroup {
                    Text(item.answer)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .padding(.vertical, Theme.Spacing.xxs)
                } label: {
                    Text(item.question).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.tap, alignment: .leading)
                }
                .tint(Theme.accent)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Help center")
        .navigationBarTitleDisplayMode(.inline)
    }
}
