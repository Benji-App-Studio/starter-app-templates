/// A way to divide the week, before it is fitted to one person.
struct PlanSplit: Sendable {
    let name: String
    let days: [Day]

    struct Day: Sendable {
        let name: String
        /// Most important first: a short session keeps the top of the list.
        let slots: [PlanSlot]
    }
}
