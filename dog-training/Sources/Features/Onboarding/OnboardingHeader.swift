import SwiftUI

/// Over the scene: the back arrow, and on a light strip the section's name with a progress bar of one part per
/// section, each in its section's colour.
struct OnboardingHeader: View {
    let section: OnboardingSection
    let position: (index: Int, count: Int)
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ChromeButton(symbol: "chevron.left", label: "Back", action: onBack)
            HStack(spacing: Theme.Spacing.sm) {
                Text(section.title)
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
                    .contentTransition(.interpolate)
                HStack(spacing: Theme.Spacing.xxs) {
                    ForEach(OnboardingSection.allCases, id: \.self) { bar(for: $0) }
                }
                .frame(height: Theme.Size.progressBar)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(height: Theme.Size.chrome)
            .background(Theme.surface.opacity(0.92), in: .capsule)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(section.title)
            .accessibilityValue("Question \(position.index) of \(position.count)")
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.gutter)
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }

    private func bar(for part: OnboardingSection) -> some View {
        let order = OnboardingSection.allCases
        let current = order.firstIndex(of: section) ?? 0
        let mine = order.firstIndex(of: part) ?? 0
        let fill: Double = mine < current ? 1 : mine > current ? 0 : Double(position.index) / Double(position.count)
        return GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Capsule().fill(part.color).frame(width: proxy.size.width * fill)
            }
        }
    }
}
