import SwiftUI

/// A row of round choices for one `Choice` type. Single choice by default; tapping the chosen one clears it.
struct ChoiceRow<Value: Choice>: View {
    @Binding var selection: String?
    var options: [Value] = Array(Value.allCases)
    var size: CGFloat = Theme.Size.choice

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.xs) {
            ForEach(options) { option in
                ChoiceCircle(title: option.title, icon: option.icon, usesSymbol: option.usesSymbol,
                             isOn: selection == option.rawValue, size: size) {
                    selection = selection == option.rawValue ? nil : option.rawValue
                }
                .frame(maxWidth: .infinity)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
