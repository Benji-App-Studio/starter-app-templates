/// One medal: what it's for, its glyph, and how close you are.
struct Medal: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let progress: Int
    let target: Int

    var isEarned: Bool { progress >= target }
    var fraction: Double { target > 0 ? min(Double(progress) / Double(target), 1) : 0 }
}
