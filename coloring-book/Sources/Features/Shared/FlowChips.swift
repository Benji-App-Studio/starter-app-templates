import SwiftUI

/// A few tappable words that wrap onto as many lines as they need.
struct FlowChips: View {
    let titles: [String]
    let onPick: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.xs)], alignment: .leading, spacing: Theme.Spacing.xs) {
            ForEach(titles, id: \.self) { title in
                Button {
                    onPick(title)
                } label: {
                    Text(title)
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .background(Theme.surface, in: .capsule)
                        .overlay { Capsule().strokeBorder(Theme.hairline) }
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
