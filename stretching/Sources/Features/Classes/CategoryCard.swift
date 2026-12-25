import SwiftUI

/// A big category card: name, what it is for, how many classes and hours, and Noa in a pose.
struct CategoryCard: View {
    let category: ClassCategory
    @Environment(\.dynamicTypeSize) private var typeSize

    private var classes: [StretchClass] { Catalog.classes(in: category) }

    private var hours: String {
        let minutes = classes.reduce(0) { $0 + $1.minutes }
        let value = Double(minutes) / 60
        if value < 1 { return "\(minutes) min" }
        let text = value.formatted(.number.precision(.fractionLength(0...1)))
        return text == "1" ? "1 hour" : "\(text) hours"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(category.title)
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Text(category.blurb)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text("\(classes.count == 1 ? "1 class" : "\(classes.count) classes") | \(hours)")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.top, Theme.Spacing.xxs)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                Image(category.art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 110, height: 96)
                    .accessibilityHidden(true)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
