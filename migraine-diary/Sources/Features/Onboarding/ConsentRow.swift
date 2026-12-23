import SwiftUI

/// A checkbox row for an agreement. Required ones say so.
struct ConsentRow<Label: View>: View {
    let isOn: Bool
    var required = false
    let toggle: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Button(action: toggle) {
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isOn ? Theme.accent : Theme.faint)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget, alignment: .topLeading)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isOn ? "Checked" : "Not checked")
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                label
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if required {
                    Text("Required")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.faint)
                }
            }
            .padding(.top, Theme.Spacing.xxs)
            .contentShape(.rect)
            .onTapGesture(perform: toggle)
        }
        .motion(Motion.quick, value: isOn)
    }
}
