import SwiftUI

struct DiaryRow: View {
    let entry: DiaryEntry
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                Group {
                    if let art = entry.art {
                        art.image.resizable().scaledToFit()
                    } else {
                        Image(systemName: entry.symbol)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(entry.tint)
                    }
                }
                .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                .background(entry.tint.opacity(0.14), in: .circle)
                if !isLast {
                    Theme.hairline.frame(width: Theme.Stroke.selected)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(entry.date, format: .dateTime.weekday(.abbreviated).day().month().hour().minute())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(entry.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                if let detail = entry.detail, !detail.isEmpty {
                    Text(detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .accessibilityElement(children: .combine)
    }
}
