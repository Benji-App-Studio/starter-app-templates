import SwiftUI

/// A pill choice: budget frequency, account, repeat rule, filters. Selected chips take the rose wash.
struct Chip: View {
    @Environment(AppModel.self) private var model
    let title: String
    var symbol: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol {
                    Image(systemName: symbol)
                        .imageScale(.small)
                }
                Text(title)
                    .lineLimit(1)
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.pill)
            .background(isSelected ? Theme.accentWash : Theme.fill, in: .capsule)
            .overlay {
                Capsule().strokeBorder(Theme.accent.opacity(isSelected ? 0.5 : 0), lineWidth: Theme.Stroke.hairline)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { old, new in !old && new && model.haptics }
    }
}
