import SwiftUI

/// A session still to do: a quiet number, the routine the rotation puts here, its planned set
/// blocks, and a play cell (amber on the one to start now).
struct PendingSlot: View {
    let number: Int
    let routine: Routine?
    let isNext: Bool

    static func detail(_ routine: Routine?, isNext: Bool) -> String {
        guard let routine else { return "No routine yet, starts an empty workout" }
        let shape = "\(Formats.count(routine.entries.count, "exercise")), \(Formats.count(routine.setCount, "set"))"
        return isNext ? "Up next, \(shape)" : shape
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Text(number, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(isNext ? Theme.ink : Theme.muted)
                .frame(width: Theme.Size.setColumn, height: Theme.Size.tapTarget)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(routine?.name ?? "Empty workout")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(Self.detail(routine, isNext: isNext))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isNext ? Theme.accent : Theme.muted)
                        .lineLimit(2)
                }
                if let routine {
                    SetBlocks(groups: BlockGroups.planned(routine))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "play.fill")
                .font(Theme.Icon.cell)
                .foregroundStyle(isNext ? Theme.onAccent : Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(isNext ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(.rect)
    }
}
