import SwiftUI

/// Something leaves can buy: what it is, a line of detail and its price. Dimmed when it does not
/// apply right now.
struct StoreRow: View {
    let symbol: String
    let title: String
    let detail: String
    let price: Int
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accentSoft, in: .circle)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                LeafLabel(count: price, font: Theme.Typeface.headline)
            }
            .padding(Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
