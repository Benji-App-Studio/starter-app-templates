import SwiftUI

/// The program card: the routine that has waited longest, every exercise in it with its target sets
/// and last time's top set, and one button to start it.
struct UpNextPanel: View {
    let routine: Routine
    let lines: [ProgramLine]
    let units: WeightUnit
    let onStart: () -> Void

    var body: some View {
        TablePanel {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text("Up next")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                    Text(routine.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(RoutineMeta.line(routine))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                SetBlocks(groups: BlockGroups.planned(routine))
                    .padding(.top, Theme.Spacing.xxs)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(lines) { line in
                TableDivider()
                ProgramLineRow(line: line, units: units)
            }
            TableDivider()
            PrimaryButton(title: "Start \(routine.name)", systemImage: "play.fill", action: onStart)
                .padding(Theme.Spacing.md)
        }
    }
}
