import SwiftUI

/// The sales page as the last quiz step.
struct ProgramStep: View {
    let context: QuizContext

    var body: some View {
        ProgramPage(answers: context.values, onContinue: context.next)
    }
}
