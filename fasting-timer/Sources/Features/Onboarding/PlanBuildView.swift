import SwiftUI

/// The plan, line by line, as it is computed from the answers: three real lines over about
/// 1.2 s, then the ring above turns gold and the button wakes. The three slots are reserved from
/// the start, so nothing below moves while the lines arrive.
struct PlanBuildView: View {
    let answers: [String: String]
    let onBuilt: () -> Void

    @State private var revealed = 0

    private static let lineDelay = Duration.milliseconds(400)

    var body: some View {
        let plan = FastingProtocol.with(id: FastingPreferences.protocolID(forExperience: answers["experience"]))
        let start = FastCalendar.time(hour: FastingPreferences.startHour(forLastMeal: answers["lastMeal"]), minute: 0)
        let eatingStarts = start.addingTimeInterval(TimeInterval(plan.fastHours) * 3600)
        let lines = [
            PlanLine(symbol: "circle.dashed", title: "\(plan.id), \(plan.name)", detail: "\(plan.fastHours) hours fasting, \(plan.eatHours) eating"),
            PlanLine(symbol: "moon", title: "Fast from \(FastFormat.time(start))", detail: "Eating window opens at \(FastFormat.time(eatingStarts))"),
            PlanLine(symbol: "bell", title: "Reminder at \(FastFormat.time(start))", detail: "Turn it on in Settings when you are ready"),
        ]

        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines.indices, id: \.self) { index in
                PlanLineRow(line: lines[index])
                    .opacity(index < revealed ? 1 : 0)
                if index < lines.count - 1 {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: Theme.Stroke.hairline)
                        .opacity(index < revealed - 1 ? 1 : 0)
                }
            }
        }
        .task(build)
    }

    private func build() async {
        for line in 1...3 {
            try? await Task.sleep(for: Self.lineDelay)
            guard !Task.isCancelled else { return }
            withAnimation(Motion.step) { revealed = line }
        }
        onBuilt()
    }
}
