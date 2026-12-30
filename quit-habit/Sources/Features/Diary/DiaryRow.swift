import SwiftUI

/// One entry on the timeline: a card with its type and time, its face or icon, what was written
/// and the facts logged with it. The rail runs behind the left edge.
struct DiaryRow: View {
    let entry: DiaryEntry
    let railAbove: Bool
    let railBelow: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if entry.isCompact {
                compactCard
            } else {
                card
            }
        }
        .padding(.leading, Theme.Size.timelineRail + Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.sm)
        .background(alignment: .topLeading) {
            DiaryRail(tint: entry.kind.tint, above: railAbove, below: railBelow,
                      nodeCenter: entry.isCompact ? Theme.Size.diaryCompactNodeCenter : Theme.Size.diaryNodeCenter)
        }
        .accessibilityElement(children: .combine)
    }

    /// Trophies and the first day: one line, so a run of wins does not bury what the person wrote.
    private var compactCard: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if !typeSize.isAccessibilitySize {
                DiaryGlyph(entry: entry, size: Theme.Size.goalIcon)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs / 2) {
                Text(entry.label)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(entry.kind.ink)
                Text(entry.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                if typeSize.isAccessibilitySize { time }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize { time }
            if entry.opensDetail {
                chevron
            }
        }
        .card(padding: Theme.Spacing.sm)
    }

    private var time: some View {
        Text(entry.date, format: .dateTime.hour().minute())
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .monospacedDigit()
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            AdaptiveStack(alignment: .leading, rowAlignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Label(entry.label, systemImage: entry.kind.symbol)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(entry.kind.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                time
            }
            HStack(spacing: Theme.Spacing.sm) {
                DiaryGlyph(entry: entry)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(entry.title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    if let subtitle = entry.subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if entry.opensDetail {
                    chevron
                }
            }
            if let note = entry.note {
                // The person's own words, marked off like a quote.
                Text(note)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, Theme.Spacing.sm)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(entry.kind.tint)
                            .frame(width: Theme.Stroke.progress - 1)
                    }
            }
            if let strength = entry.strength {
                StrengthMeter(before: strength.before, after: strength.after)
            }
            if !entry.tags.isEmpty {
                WrapLayout(spacing: Theme.Spacing.xs) {
                    ForEach(entry.tags) { tag in
                        DiaryTagView(tag: tag)
                    }
                }
            }
        }
        .card()
    }
}
