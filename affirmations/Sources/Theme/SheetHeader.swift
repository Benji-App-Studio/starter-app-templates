import SwiftUI

/// The title row of a sheet: one plain text or icon button on the leading edge, an optional one on
/// the trailing edge, and the big serif title underneath.
struct SheetHeader: View {
    let title: String
    var leading: SheetHeaderAction?
    var trailing: SheetHeaderAction?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                if let leading { SheetHeaderButton(action: leading) }
                Spacer(minLength: Theme.Spacing.sm)
                if let trailing { SheetHeaderButton(action: trailing) }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SheetHeaderAction {
    var title: String
    var symbol: String?
    let action: () -> Void

    static func close(_ action: @escaping () -> Void) -> SheetHeaderAction {
        SheetHeaderAction(title: "Close", symbol: "xmark", action: action)
    }
}

private struct SheetHeaderButton: View {
    let action: SheetHeaderAction

    var body: some View {
        Button(action: action.action) {
            Group {
                if let symbol = action.symbol {
                    Image(systemName: symbol)
                        .font(.body.weight(.medium))
                        .accessibilityLabel(action.title)
                } else {
                    Text(action.title)
                        .font(Theme.Typeface.body.weight(.medium))
                }
            }
            .foregroundStyle(Theme.ink)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget, alignment: action.symbol == nil ? .center : .leading)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
