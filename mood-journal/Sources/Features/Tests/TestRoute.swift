/// The page of one test, and the card it grows out of (nil: it slides in).
struct TestRoute: Hashable {
    let id: String
    let source: String?
}
