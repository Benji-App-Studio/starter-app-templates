import SwiftUI

/// "Weight  Dec 14   4.2 kg ›" inside the Growth and Health cards: art, serif label, date, value.
struct LinkRow: View {
    let icon: String
    let title: String
    var detail: String?
    var value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                ArtIcon(name: icon, size: 34)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                    if let detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                if let value {
                    Text(value)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.trailing)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
