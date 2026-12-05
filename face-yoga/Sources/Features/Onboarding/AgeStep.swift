import SwiftUI

/// "How old are you?" A wheel in the same box the name field uses.
struct AgeStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var age = AgeStep.fallback

    private static let range = 16...90
    private static let fallback = 30

    var body: some View {
        StepScaffold(title: title) {
            Picker("Age", selection: $age) {
                ForEach(Self.range, id: \.self) { value in
                    Text("\(value)").font(Theme.Typeface.title2).tag(value)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .padding(.top, Theme.Spacing.md)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear {
            age = model.answer(Profile.Key.age).flatMap(Int.init) ?? Self.fallback
            model.setAnswer("\(age)", for: Profile.Key.age)
        }
        .onChange(of: age) { _, value in
            model.setAnswer("\(value)", for: Profile.Key.age)
        }
        .sensoryFeedback(.selection, trigger: age)
    }
}
