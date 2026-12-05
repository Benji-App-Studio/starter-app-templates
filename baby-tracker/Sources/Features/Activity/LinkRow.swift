import SwiftUI

/// "Weight  4.2 kg  ›" inside the Growth and Health cards.
struct LinkRow: View {
    let title: String
    let value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
                Spacer()
                if let value {
                    Text(value)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .frame(minHeight: 46)
            .overlay(alignment: .top) { Divider().overlay(Theme.hairline) }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
