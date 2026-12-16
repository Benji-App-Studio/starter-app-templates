import SwiftUI

/// The small white tile at the start of an option row: a tinted symbol or an emoji.
struct OptionTile: View {
    let option: OnboardingOption

    var body: some View {
        Group {
            if let emoji = option.emoji {
                Text(emoji).font(.title3)
            } else if let symbol = option.symbol {
                Image(systemName: symbol, variableValue: option.level)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(option.tint ?? Theme.accent)
            }
        }
        .frame(width: 36, height: 36)
        .background(Theme.surface, in: .rect(cornerRadius: 10))
        .accessibilityHidden(true)
    }
}
