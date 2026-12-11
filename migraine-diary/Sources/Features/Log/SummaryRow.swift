import SwiftUI

/// One section of the summary: the step's symbol and name, what was recorded, and a chevron to edit.
struct SummaryRow: View {
    let step: LogStep
    let value: String
    var tint: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Image(systemName: step.symbol)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(tint ?? Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background((tint ?? Theme.accent).opacity(Theme.tintOpacity), in: .rect(cornerRadius: Theme.Radius.small))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(step.title)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    Text(value)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.faint)
                    .padding(.top, Theme.Spacing.sm)
            }
            .card(padding: Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit")
    }
}
