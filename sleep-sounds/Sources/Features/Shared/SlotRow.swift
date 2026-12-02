import SwiftUI

/// An empty place that is itself the action: a dashed outline where a row will be, what goes
/// there, and what it would hold. Used for tonight's mix before it is saved, the plan on an empty
/// mixer, and tonight on an empty sleep log.
struct SlotRow<Leading: View>: View {
    let title: String
    let detail: String
    let action: () -> Void
    @ViewBuilder let leading: Leading

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                leading
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "plus")
                    .font(Theme.Typeface.headline)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.slotRow)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: Theme.Stroke.slotDash))
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
        .accessibilityValue(detail)
    }
}
