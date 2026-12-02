import SwiftUI

/// An empty socket on the board, the place a new key would go: a dashed outline a step below the
/// surface with a dashed circle where a key's ring sits. The empty slot is itself the action.
/// `isTile` lays it out like a habit key in the two-column board; otherwise it is one wide row.
struct AddSocket: View {
    let title: String
    var detail: String?
    var symbol = "plus"
    var isTile = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            content
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.md)
                .frame(
                    maxWidth: .infinity,
                    minHeight: isTile ? Theme.Size.keyMinHeight : Theme.Size.socketRow,
                    maxHeight: isTile ? .infinity : nil,
                    alignment: .topLeading
                )
                .background {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .fill(Theme.sunken)
                        .strokeBorder(Theme.track, style: StrokeStyle(lineWidth: Theme.Line.mark, dash: Theme.Line.socketDash))
                }
                .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }

    @ViewBuilder private var content: some View {
        if isTile {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                socket(size: Theme.Size.holdRing)
                Text(title)
                    .font(Theme.Typeface.label)
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let detail {
                    detailText(detail)
                }
            }
        } else {
            HStack(spacing: Theme.Spacing.sm) {
                socket(size: Theme.Size.socketCircle)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.label)
                    if let detail {
                        detailText(detail)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: .infinity)
        }
    }

    private func socket(size: CGFloat) -> some View {
        Image(systemName: symbol)
            .font(isTile ? .title3 : .body)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .foregroundStyle(Theme.accent)
            .frame(width: size, height: size)
            .background {
                Circle()
                    .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: Theme.Line.mark, dash: Theme.Line.socketDash))
            }
            .accessibilityHidden(true)
    }

    private func detailText(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .multilineTextAlignment(.leading)
    }
}
