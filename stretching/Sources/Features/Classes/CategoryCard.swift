import SwiftUI

/// A big category card: name, what it is for, how many classes and how long, and Noa in a pose. The
/// band is the yarn this kind of class adds to your mat.
struct CategoryCard: View {
    let category: ClassCategory
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private var classes: [StretchClass] { Catalog.classes(in: category) }

    /// "6 classes, 7 to 21 min"
    private var line: String {
        let minutes = classes.map { $0.minutes(at: model.level) }
        let count = classes.count == 1 ? "1 class" : "\(classes.count) classes"
        guard let least = minutes.min(), let most = minutes.max() else { return count }
        return least == most ? "\(count), \(least) min" : "\(count), \(least) to \(most) min"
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
                Text(line)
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
        .padding(.leading, 18)
        .overlay(alignment: .leading) {
            WovenMat(stripes: [MatStripe(color: category.thread, weight: 1)], fringe: 0).frame(width: 18)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
