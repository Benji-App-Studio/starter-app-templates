import SwiftUI

/// The app's name in the library's top bar. It takes the space the buttons leave: whole at its
/// full size, then a step smaller, and not at all once even the smallest step would be cut off.
struct LibraryWordmark: View {
    @ScaledMetric(relativeTo: .title3) private var size: CGFloat = 20

    private static let steps: [CGFloat] = [1, 0.9, 0.8, 0.7, 0.6]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Self.steps, id: \.self) { step in
                Text(AppConfig.name)
                    .font(.system(size: size * step, weight: .semibold, design: .serif).italic())
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
            Color.clear.frame(height: 1)
        }
        .padding(.leading, Theme.Spacing.xxs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppConfig.name)
        .accessibilityAddTraits(.isHeader)
    }
}
