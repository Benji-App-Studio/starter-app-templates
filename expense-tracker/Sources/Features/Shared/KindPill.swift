import SwiftUI

/// EXPENSE / INCOME / TRANSFER at the top of the editor: outlined pills with a coloured icon.
struct KindPill: View {
    let kind: EntryKind
    let isSelected: Bool
    let action: () -> Void

    private var color: Color {
        switch kind {
        case .expense: Theme.over
        case .income: Theme.positive
        case .transfer: Theme.color(5)
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: kind.symbol)
                    .foregroundStyle(color)
                    .imageScale(.small)
                Text(kind.title.uppercased())
                    .tracking(Theme.tracking * 0.6)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(Theme.Typeface.caption)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: 36)
            .background(isSelected ? color.opacity(0.1) : .clear, in: .capsule)
            .overlay { Capsule().strokeBorder(isSelected ? color : Theme.rule, lineWidth: isSelected ? Theme.Stroke.selected : 1) }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .frame(minHeight: Theme.Size.hit)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
