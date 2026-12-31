import Foundation

/// The training splits behind the starter routines. `PlanBuilder` picks one from the answers and fits
/// it to the person's equipment and minutes.
enum StarterPlans {
    static let fullBody = PlanSplit(name: "Full body A / B", days: [
        PlanSplit.Day(name: "Full Body A", slots: [
            PlanSlot(.squat), PlanSlot(.press), PlanSlot(.pulldown), PlanSlot(.overhead, first: "dumbbell-shoulder-press"),
            PlanSlot(.secondCore), PlanSlot(.legCurl), PlanSlot(.curl), PlanSlot(.calves),
        ]),
        PlanSplit.Day(name: "Full Body B", slots: [
            PlanSlot(.hinge, first: "deadlift"), PlanSlot(.inclinePress), PlanSlot(.row, first: "seated-cable-row"),
            PlanSlot(.legPress), PlanSlot(.core), PlanSlot(.lateral), PlanSlot(.triceps), PlanSlot(.calves),
        ]),
    ])

    static let pushPullLegs = PlanSplit(name: "Push / Pull / Legs", days: [
        PlanSplit.Day(name: "Push", slots: [
            PlanSlot(.press), PlanSlot(.overhead), PlanSlot(.inclinePress), PlanSlot(.lateral),
            PlanSlot(.triceps), PlanSlot(.fly), PlanSlot(.secondTriceps), PlanSlot(.secondCore),
        ]),
        PlanSplit.Day(name: "Pull", slots: [
            PlanSlot(.pulldown, first: "pull-up"), PlanSlot(.row), PlanSlot(.hinge, first: "deadlift"), PlanSlot(.rearDelt),
            PlanSlot(.curl), PlanSlot(.secondCurl), PlanSlot(.core), PlanSlot(.pulldown),
        ]),
        PlanSplit.Day(name: "Legs", slots: [
            PlanSlot(.squat), PlanSlot(.hinge), PlanSlot(.legPress), PlanSlot(.legCurl),
            PlanSlot(.calves), PlanSlot(.legExtension), PlanSlot(.core), PlanSlot(.secondCore),
        ]),
    ])

    static let upperLower = PlanSplit(name: "Upper / Lower", days: [
        PlanSplit.Day(name: "Upper A", slots: [
            PlanSlot(.press), PlanSlot(.row), PlanSlot(.overhead), PlanSlot(.pulldown),
            PlanSlot(.curl), PlanSlot(.triceps), PlanSlot(.lateral), PlanSlot(.rearDelt),
        ]),
        PlanSplit.Day(name: "Lower A", slots: [
            PlanSlot(.squat), PlanSlot(.hinge), PlanSlot(.legPress), PlanSlot(.legCurl),
            PlanSlot(.calves), PlanSlot(.core), PlanSlot(.legExtension), PlanSlot(.secondCore),
        ]),
        PlanSplit.Day(name: "Upper B", slots: [
            PlanSlot(.inclinePress, first: "incline-bench-press"), PlanSlot(.pulldown, first: "pull-up"),
            PlanSlot(.overhead, first: "dumbbell-shoulder-press"), PlanSlot(.row, first: "seated-cable-row"),
            PlanSlot(.secondCurl), PlanSlot(.secondTriceps), PlanSlot(.rearDelt), PlanSlot(.fly),
        ]),
        PlanSplit.Day(name: "Lower B", slots: [
            PlanSlot(.hinge, first: "deadlift"), PlanSlot(.squat, first: "front-squat"),
            PlanSlot(.legPress, first: "bulgarian-split-squat"), PlanSlot(.legCurl, first: "hip-thrust"),
            PlanSlot(.core), PlanSlot(.calves), PlanSlot(.legExtension), PlanSlot(.secondCore),
        ]),
    ])
}
