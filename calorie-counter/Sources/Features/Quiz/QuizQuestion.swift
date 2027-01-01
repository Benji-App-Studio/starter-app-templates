import Foundation

/// A question with options. One answer moves on by itself; several wait for Next.
struct QuizQuestion {
    let title: String
    /// Why it is asked, in one line.
    var detail: String?
    let options: [QuizOption]
    var allowsSeveral = false
    /// The option that clears the others ("None of these").
    var exclusive: String?
}
