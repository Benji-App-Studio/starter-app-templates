import SwiftUI

/// One logged drink: its cup, the amount and the time, then a track of where it took the day with
/// the running total ("1,250 ml so far", or "goal met" once the goal is reached), and a remove
/// button. VoiceOver hears one row ("250 ml, 9:41, 1,250 ml so far") and offers the list's swipe
/// Delete as its action; at accessibility text sizes the time goes under the amount and the track
/// steps aside for the words.
struct DrinkRow: View {
    let drink: Drink
    /// Everything logged today before this drink.
    let beforeMl: Int
    let goalMl: Int
    let unit: VolumeUnit
    let onRemove: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var afterMl: Int { beforeMl + drink.amountMl }
    private var metGoal: Bool { afterMl >= goalMl }

    private var running: String {
        let total = Volume.amount(afterMl, in: unit)
        return metGoal ? "\(total), goal met" : "\(total) so far"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CupGlyph(amountMl: drink.amountMl)
                .frame(width: Theme.Size.symbolColumn)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                let layout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                layout {
                    Text(Volume.amount(drink.amountMl, in: unit))
                        .font(Theme.Typeface.numeralRow)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    if !dynamicTypeSize.isAccessibilitySize {
                        Spacer(minLength: Theme.Spacing.xs)
                    }
                    Text(drink.loggedAt, format: .dateTime.hour().minute())
                        .font(Theme.Typeface.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
                HStack(spacing: Theme.Spacing.sm) {
                    if !dynamicTypeSize.isAccessibilitySize {
                        PourTrack(beforeMl: beforeMl, amountMl: drink.amountMl, goalMl: goalMl)
                    }
                    Text(running)
                        .font(Theme.Typeface.caption.weight(metGoal ? .semibold : .regular))
                        .monospacedDigit()
                        .foregroundStyle(metGoal ? Theme.accentInk : Theme.secondary)
                        .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Remove \(Volume.amount(drink.amountMl, in: unit))", systemImage: "trash", action: onRemove)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
                .buttonStyle(.borderless)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Volume.amount(drink.amountMl, in: unit)), \(drink.loggedAt.formatted(date: .omitted, time: .shortened)), \(running)")
    }
}
