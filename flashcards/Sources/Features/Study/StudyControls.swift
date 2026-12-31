import SwiftUI

/// Under the card: "Show answer" or the answer field first, then the two grades. The old row drops away
/// before the new one comes up.
struct StudyControls: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let session: StudySession
    let ink: Color
    let isTyping: Bool
    let canType: Bool
    @Binding var typed: String
    /// What was in the field when the card was turned.
    let answerGiven: String
    let onReveal: () -> Void
    let onToggleTyping: () -> Void
    let onGrade: (Grade) -> Void

    /// Nothing to answer once the last card is on its way to the pile.
    private var hasCard: Bool { session.current != nil }
    private var showsQuestionRow: Bool { hasCard && !session.revealed }
    /// Large text needs the room of the keyboard for the answer.
    private var wantsKeyboard: Bool { hasCard && canType && !(session.revealed && typeSize.isAccessibilitySize) }

    var body: some View {
        ZStack(alignment: .bottom) {
            // The answer field stays in place under the grades and under "Show answer", so the keyboard
            // stays up from card to card. It also stays after the last card, until its keyboard has gone.
            if isTyping || showsQuestionRow {
                HStack(spacing: Theme.Spacing.xs) {
                    typingButton
                        .disabled(!canType)
                        .opacity(canType ? 1 : 0.4)
                    ZStack {
                        if isTyping {
                            TypeAnswerField(text: $typed, wantsKeyboard: wantsKeyboard, onCheck: onReveal)
                                .opacity(canType ? 1 : 0)
                                .allowsHitTesting(canType)
                                .accessibilityHidden(!canType)
                        }
                        if !isTyping || !canType {
                            PrimaryButton(title: "Show answer", look: .paper, action: onReveal)
                        }
                    }
                }
                .opacity(showsQuestionRow ? 1 : 0)
                .allowsHitTesting(showsQuestionRow)
                .accessibilityHidden(!showsQuestionRow)
                .transition(panel)
            }
            if hasCard, session.revealed {
                VStack(spacing: Theme.Spacing.sm) {
                    if isTyping, !answerGiven.isEmpty, let card = session.current { verdict(card) }
                    GradeBar(notQuiteGap: session.preview(.notQuite), gotItGap: session.preview(.gotIt), onGrade: onGrade)
                }
                .transition(panel)
            }
        }
        .frame(minHeight: 64, alignment: .bottom)
    }

    private var typingButton: some View {
        Button(action: onToggleTyping) {
            Label(isTyping ? "Stop typing" : "Type the answer", systemImage: isTyping ? "keyboard.chevron.compact.down" : "keyboard")
                .labelStyle(.iconOnly)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(ink)
                .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                .background(ink.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private var panel: some Transition {
        AsymmetricTransition(insertion: Drawer().animation(Motion.reduced(Motion.panelUp.delay(0.1), reduceMotion: reduceMotion)),
                    removal: Drawer().animation(Motion.reduced(Motion.panelDown, reduceMotion: reduceMotion)))
    }

    private func verdict(_ card: Card) -> some View {
        let isRight = TypeAnswerField.matches(answerGiven, card.back)
        return Label(isRight ? "You typed it right" : "You typed: \(answerGiven)",
                     systemImage: isRight ? "checkmark.circle.fill" : "pencil.circle.fill")
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(ink)
            .lineLimit(2)
    }
}
