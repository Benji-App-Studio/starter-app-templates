/// One slot in the card of the book: the sessions of one kind on one day, or one of them.
struct BookHole: Identifiable, Hashable {
    /// 0 to 6, from the first day of the week.
    let day: Int
    let kind: Category
    let minutes: Int
    /// Up to three sessions of one kind and day lie under each other. From four on they share one slot.
    let place: Int
    let places: Int

    var id: String { "\(day).\(kind.rawValue).\(place)" }

    /// How much of the day's width the slot takes.
    var width: Double { min(0.86, 0.22 + 0.064 * Double(minutes)) }
}
