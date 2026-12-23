import SwiftUI

/// Today's free page: one line of what it is, and the page itself.
struct DailyCard: View {
    let page: ColoringPage
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Color today's page")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    Text("Every day brings a free page: today it is \(page.title).")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                PageThumbnail(pageID: page.id)
                    .frame(width: 96, height: 96)
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline) }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline) }
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
