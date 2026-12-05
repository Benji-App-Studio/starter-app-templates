import SwiftUI

/// The back arrow, the section label ("Dog's personality 2/5") and a progress bar with one part per
/// section, each in its section's colour.
struct OnboardingHeader: View {
    let section: OnboardingSection
    let position: (index: Int, count: Int)
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")

            VStack(spacing: Theme.Spacing.xs) {
                Text("\(section.title) \(position.index)/\(position.count)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(section.color)
                    .contentTransition(.numericText())
                HStack(spacing: Theme.Spacing.xxs) {
                    ForEach(OnboardingSection.allCases, id: \.self) { part in
                        bar(for: part)
                    }
                }
                .frame(height: Theme.Size.progressBar)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(section.title)
            .accessibilityValue("Question \(position.index) of \(position.count)")
            .animation(Motion.value, value: position.index)

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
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
