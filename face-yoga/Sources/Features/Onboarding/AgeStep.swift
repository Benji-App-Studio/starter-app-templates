import SwiftUI

/// "How old are you?" One centred number field in the same box the name question uses, with the
/// number pad. Continue waits for an age between 16 and 90.
struct AgeStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var text = ""
    @FocusState private var focused: Bool

    private static let range = 16...90
    private var age: Int? { Int(text).flatMap { Self.range.contains($0) ? $0 : nil } }
    private var showsHint: Bool { !text.isEmpty && age == nil && text.count >= 2 }

    var body: some View {
        StepScaffold(title: title) {
            VStack(spacing: Theme.Spacing.xs) {
                TextField("Your age", text: $text)
                    .font(Theme.Typeface.title2.monospacedDigit())
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .focused($focused)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.answerField)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.row)
                            .strokeBorder(focused ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
                    }
                    .accessibilityLabel("Age")
                Text("Ages \(Self.range.lowerBound) to \(Self.range.upperBound)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(showsHint ? Theme.accent : Theme.muted)
                    .animation(Motion.quick, value: showsHint)
            }
            .padding(.top, Theme.Spacing.section)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: age != nil, action: leave)
        }
        .onAppear {
            text = model.answer(Profile.Key.age) ?? ""
            focused = true
        }
        .onChange(of: text) { _, value in
            let digits = String(value.filter(\.isNumber).prefix(2))
            if digits != value { text = digits }
            model.setAnswer(age.map(String.init), for: Profile.Key.age)
        }
    }

    /// Puts the keyboard away before the next step comes in.
    private func leave() {
        guard age != nil else { return }
        focused = false
        onNext()
    }
}
