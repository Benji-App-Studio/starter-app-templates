import SwiftUI

/// One of the reader's saved words, a different one each day, with a share button.
struct WordOfTheDay: View {
    let words: [BookNote]

    private var word: BookNote? {
        words.isEmpty ? nil : words[DayKey.today % words.count]
    }

    var body: some View {
        if let word {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(word.text)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                    if !word.detail.isEmpty {
                        Text(word.detail)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    if let title = word.book?.title {
                        Text("From \(title)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                ShareLink(item: word.detail.isEmpty ? word.text : "\(word.text): \(word.detail)") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .accessibilityLabel("Share word")
            }
            .card()
        } else {
            Text("Save new words while you read and one shows up here every day.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .card()
        }
    }
}
