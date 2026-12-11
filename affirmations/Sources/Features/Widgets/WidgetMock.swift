import SwiftUI

/// A drawn phone showing where widgets go: the Lock Screen (date line, clock, two small widgets)
/// or the Home Screen (one medium widget above a grid of icons). Outline only, like a diagram.
struct WidgetMock: View {
    enum Screen { case lock, home }

    let screen: Screen
    let line: String

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Capsule()
                .strokeBorder(Theme.ink.opacity(0.25), lineWidth: 1.5)
                .frame(width: 70, height: 22)
            switch screen {
            case .lock: lockScreen
            case .home: homeScreen
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 280)
        .frame(height: 300)
        .background(Theme.surface.opacity(0.55), in: UnevenRoundedRectangle(topLeadingRadius: 44, topTrailingRadius: 44))
        .overlay {
            UnevenRoundedRectangle(topLeadingRadius: 44, topTrailingRadius: 44)
                .strokeBorder(Theme.ink.opacity(0.2), lineWidth: 1.5)
        }
        .mask(LinearGradient(colors: [.black, .black, .black.opacity(0)], startPoint: .top, endPoint: .bottom))
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private var lockScreen: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Thu 1  \(line)")
                .font(Theme.Typeface.caption.weight(.medium))
                .lineLimit(1)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .overlay { Capsule().strokeBorder(Theme.accent, lineWidth: 1.5) }
            Text("9:41")
                .font(.system(size: 64, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.ink.opacity(0.25))
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(0..<2, id: \.self) { _ in
                    Text("Your affirmation goes here")
                        .font(Theme.Typeface.label)
                        .multilineTextAlignment(.leading)
                        .padding(Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.accent, lineWidth: 1.5) }
                }
            }
        }
        .foregroundStyle(Theme.ink)
    }

    private var homeScreen: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(line)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(Theme.Spacing.sm)
                .frame(maxWidth: .infinity, minHeight: 96)
                .background(Theme.petal.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.card))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.accent, lineWidth: 1.5) }
            ForEach(0..<2, id: \.self) { _ in
                HStack(spacing: Theme.Spacing.md) {
                    ForEach(0..<4, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Theme.ink.opacity(0.2), lineWidth: 1.5)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }
}
