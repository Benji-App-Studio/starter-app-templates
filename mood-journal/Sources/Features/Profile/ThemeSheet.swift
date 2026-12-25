import SwiftUI

/// "Color theme": Light, Dark or Same as System.
struct ThemeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model

    private let options: [Appearance] = [.light, .dark, .system]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Color theme")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            ForEach(options) { option in
                let isOn = model.appearance == option
                Button {
                    model.appearance = option
                    dismiss()
                } label: {
                    HStack {
                        Text(option == .system ? "Same as system" : option.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isOn ? Theme.plum : Theme.hairline)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .padding(Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .paperBackground()
        .presentationDetents([.medium])
        .sensoryFeedback(.selection, trigger: model.appearance)
    }
}
