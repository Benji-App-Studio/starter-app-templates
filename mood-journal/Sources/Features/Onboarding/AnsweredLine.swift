import SwiftUI

/// A page already answered, folded into one quiet journal sentence: the question in the serif's
/// italic, the answer after it in ink.
struct AnsweredLine: View {
    let question: String
    let answer: String?

    var body: some View {
        let asked = Text(question).font(Theme.Typeface.promptSmall).foregroundStyle(Theme.secondary)
        let said = Text(answer ?? "").font(Theme.Typeface.journalSmall).foregroundStyle(Theme.ink)
        Text("\(asked)  \(said)")
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
    }
}
