import SwiftUI

/// The small set table at the top of onboarding. It stays in place while the questions change
/// beneath it, and each answer writes its row: the split, the week, then the routines and the rest
/// timer while the plan is built.
struct PlanTable: View {
    let lines: [PlanLine]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TablePanel {
            ForEach(lines) { line in
                if line.id > 1 { TableDivider() }
                PlanTableRow(line: line)
            }
        }
        .animation(reduceMotion ? nil : Motion.step, value: lines.map(\.isSet))
        .animation(reduceMotion ? nil : Motion.step, value: lines.map(\.value))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Your plan so far")
    }
}
