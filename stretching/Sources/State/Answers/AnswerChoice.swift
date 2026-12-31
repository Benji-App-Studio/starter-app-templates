import Foundation

/// An answer you can give in the first questions and change in Profile. Each one is stored by its raw
/// value, so a case you rename loses the saved answer.
protocol AnswerChoice: CaseIterable, Hashable, Identifiable, RawRepresentable where RawValue == String {
    var title: String { get }
}

extension AnswerChoice {
    nonisolated var id: String { rawValue }
}
