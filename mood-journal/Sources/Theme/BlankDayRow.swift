import SwiftUI

/// A day not written yet, set where its entry would be: a dashed dab and a line saying what is
/// missing. With an action the whole row is the way to write it; without one it only says so.
struct BlankDayRow: View {
    let day: String
    let title: String
    let detail: String
    var action: (() -> Void)?

    @ScaledMetric(relativeTo: .title3) private var dabSize = Theme.Size.dab

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(PressStyle())
                .accessibilityLabel(title)
                .accessibilityHint(detail)
        } else {
            row
                .accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        HStack(spacing: Theme.Spacing.md) {
            DayDab(mood: nil, seed: DayKey.seed(day)) {
                if action != nil {
                    Image(systemName: "plus")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(width: dabSize, height: dabSize)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.journal)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if action != nil {
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
    }
}
