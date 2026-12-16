/// Which end of the reminder window a time sheet is changing.
enum WindowEdge: Identifiable {
    case from, until

    var id: Self { self }
}
