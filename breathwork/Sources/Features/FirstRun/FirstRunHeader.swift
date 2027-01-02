import SwiftUI

/// Back, and how far you are: a strip of paper with one fold for each page.
struct FirstRunHeader: View {
    let step: FirstRunStep
    let back: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .opacity(step == .welcome ? 0 : 1)
            .disabled(step == .welcome)
            .accessibilityHidden(step == .welcome)
            .accessibilityLabel("Back")
            HStack(spacing: 2) {
                ForEach(FirstRunStep.allCases, id: \.self) { fold in
                    FoldMark(isUp: fold.rawValue.isMultiple(of: 2))
                        .fill(fold.rawValue <= step.rawValue ? Theme.accent : Theme.ink.opacity(0.14))
                }
            }
            .frame(height: 13)
            .animation(Motion.step, value: step)
            .accessibilityElement()
            .accessibilityLabel("Page \(step.rawValue + 1) of \(FirstRunStep.allCases.count)")
            Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}

/// One fold of the strip.
nonisolated private struct FoldMark: Shape {
    let isUp: Bool

    func path(in rect: CGRect) -> Path {
        let band = rect.height * 0.55, low = rect.maxY - band, high = rect.minY
        let left = isUp ? low : high, right = isUp ? high : low
        return Path { path in
            path.addLines([CGPoint(x: rect.minX, y: left), CGPoint(x: rect.maxX, y: right),
                           CGPoint(x: rect.maxX, y: right + band), CGPoint(x: rect.minX, y: left + band)])
            path.closeSubpath()
        }
    }
}
