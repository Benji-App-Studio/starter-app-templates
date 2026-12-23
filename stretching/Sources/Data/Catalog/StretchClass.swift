import Foundation

/// A guided class: a list of held poses. Length, points and calories all come from the steps.
struct StretchClass: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let category: ClassCategory
    /// 1 to 4 bolts.
    let difficulty: Int
    let focus: BodyArea
    let props: [Equipment]
    let summary: String
    let steps: [ClassStep]
    /// Free classes play without Lithe Pro.
    var isFree = false
    /// Shown under "New classes" on Home.
    var isNew = false

    /// Seconds a class runs at a level, the get-ready lead-in excluded.
    func seconds(for level: Level) -> Int {
        steps.reduce(0) { $0 + level.hold($1.seconds) }
    }

    /// Rounded minutes at the intermediate level, as the catalog lists it.
    var minutes: Int { minutes(at: .intermediate) }

    /// Rounded minutes at the person's own level, the length every class card and page shows.
    func minutes(at level: Level) -> Int {
        max(1, Int((Double(seconds(for: level)) / 60).rounded()))
    }

    var poses: [Pose] { steps.compactMap { Catalog.pose($0.poseID) } }

    /// The pose drawn on the class card: the class's longest hold.
    var art: String {
        let main = steps.max { $0.seconds < $1.seconds }?.poseID ?? steps.first?.poseID ?? ""
        return Catalog.pose(main)?.art ?? "noa-wave"
    }

    var length: ClassLength { ClassLength(minutes: minutes) }

    var propsLine: String {
        let real = props.filter { $0 != .none }
        return real.isEmpty ? "No props" : real.map(\.title).joined(separator: ", ")
    }
}
