import SwiftUI

/// EXPENSE / INCOME / TRANSFER at the top of the editor. Every pill sits on a soft card fill with
/// its coloured icon; the chosen one gains a ring in the kind's colour.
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
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: kind.symbol)
                    .foregroundStyle(color)
                Text(kind.title.uppercased())
                    .tracking(Theme.tracking * 0.6)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(Theme.Typeface.caption)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.pill)
            .background(isSelected ? Theme.card : Theme.fill, in: .capsule)
            .overlay {
                Capsule().strokeBorder(isSelected ? color : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .frame(minHeight: Theme.Size.hit)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
