import Foundation

/// One quiz step: a question with its options, single or multiple choice.
struct OnboardingQuestion: Hashable {
    let id: String
    let title: String
    let options: [String]
    /// One emoji per option, shown in front of it. Answers are stored by the option text.
    var glyphs: [String] = []
    var multiple = false

    func glyph(for option: String) -> String? {
        guard let index = options.firstIndex(of: option), index < glyphs.count else { return nil }
        return glyphs[index]
    }
}
