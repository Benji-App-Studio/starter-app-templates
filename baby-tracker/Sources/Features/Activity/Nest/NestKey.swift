import SwiftUI

/// What the pieces in the nest mean.
struct NestKey: View {
    var body: some View {
        FormGroup {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                piece("Feeds") { art("art-twig-blossom") }
                piece("Diapers") { art("art-twig-down") }
                piece("Sleep") { rope }
                piece("Pumping") { art("art-twig-berries") }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.md)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func piece(_ title: String, @ViewBuilder picture: () -> some View) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            picture().frame(height: 46)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func art(_ name: String) -> some View {
        Image(name).resizable().interpolation(.high).scaledToFit().accessibilityHidden(true)
    }

    /// A short piece of the same rope the nest has, cut from a wide ring.
    private var rope: some View {
        Canvas { context, size in
            Rope(thickness: 9).draw(in: context, from: 0, to: 30, twist: 6.4) { degrees, swing in
                CGPoint(x: 6 + (size.width - 12) * degrees / 30, y: size.height / 2 + swing)
            }
        }
        .frame(width: 54)
        .accessibilityHidden(true)
    }
}
