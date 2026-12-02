import SwiftUI

/// The week's scoreboard against its targets: sets done of the sets planned, volume and time
/// against last week. With nothing logged it still prints every target in full.
struct WeekBoard: View {
    let plan: WeekPlan
    let units: WeightUnit

    var body: some View {
        TablePanel {
            WeekBoardRow(
                label: "Sets",
                value: "\(plan.setsDone)",
                unit: plan.setsDone == 1 ? "set" : "sets",
                comparison: setsLine,
                isAhead: weekDone,
                fraction: setsFraction
            )
            TableDivider()
            WeekBoardRow(
                label: "Volume",
                value: Formats.volume(plan.volumeKg, units),
                unit: units.rawValue,
                comparison: volumeLine,
                isAhead: plan.lastWeekVolumeKg > 0 && plan.volumeKg > plan.lastWeekVolumeKg,
                fraction: ratio(plan.volumeKg, plan.lastWeekVolumeKg)
            )
            TableDivider()
            WeekBoardRow(
                label: "Time",
                value: timeFigure.value,
                unit: timeFigure.unit,
                comparison: timeLine,
                isAhead: plan.lastWeekDuration > 0 && plan.duration > plan.lastWeekDuration,
                fraction: ratio(plan.duration, plan.lastWeekDuration)
            )
        }
    }

    private var weekDone: Bool { plan.daysTrained >= plan.goal }

    private var setsLine: String {
        if weekDone { return "Plan done" }
        if plan.lacksRoutine || plan.setsPlanned == 0 { return "No routine planned" }
        return "of \(plan.setsPlanned) planned"
    }

    /// Sets toward the plan; with no routine to plan sets from, sessions toward the goal instead.
    private var setsFraction: Double {
        if weekDone { return 1 }
        if plan.lacksRoutine || plan.setsPlanned == 0 { return ratio(Double(plan.daysTrained), Double(plan.goal)) }
        return ratio(Double(plan.setsDone), Double(plan.setsPlanned))
    }

    private var volumeLine: String {
        let last = plan.lastWeekVolumeKg
        guard last > 0 else { return "Nothing logged last week" }
        if plan.volumeKg > last { return "\(Formats.volume(plan.volumeKg - last, units)) over last week" }
        return "Last week \(Formats.volume(last, units))"
    }

    /// The week's training time split into a figure and a small unit, like the other two rows:
    /// "45" min under an hour, "1:05" h past it.
    private var timeFigure: (value: String, unit: String) {
        let minutes = max(0, Int((plan.duration / 60).rounded()))
        guard minutes >= 60 else { return ("\(minutes)", "min") }
        let rest = minutes % 60
        return ("\(minutes / 60):\(rest < 10 ? "0" : "")\(rest)", "h")
    }

    private var timeLine: String {
        let last = plan.lastWeekDuration
        guard last > 0 else { return "Nothing logged last week" }
        if plan.duration > last { return "\(Formats.duration(plan.duration - last)) over last week" }
        return "Last week \(Formats.duration(last))"
    }

    /// Value over target, guarded: no target means full once anything is logged.
    private func ratio(_ value: Double, _ target: Double) -> Double {
        guard target > 0 else { return value > 0 ? 1 : 0 }
        return value / target
    }
}
