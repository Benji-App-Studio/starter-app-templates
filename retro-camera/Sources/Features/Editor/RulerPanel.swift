import SwiftUI

/// The ruler for one value, with cancel, Reset and done in place of the tool row.
struct RulerPanel: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let resetValue: Double
    let onClose: (_ keep: Bool) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            RulerSlider(title: title, value: $value, range: range)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
            HStack {
                GlyphButton(title: "Cancel", symbol: "xmark", font: .title3.weight(.semibold)) { onClose(false) }
                Spacer()
                Button {
                    withAnimation(Motion.step) { value = resetValue }
                } label: {
                    Text("Reset")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.Darkroom.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .disabled(value == resetValue)
                .opacity(value == resetValue ? 0.4 : 1)
                Spacer()
                GlyphButton(title: "Done", symbol: "checkmark", font: .title3.weight(.semibold)) { onClose(true) }
            }
            .frame(minHeight: 60)
            .padding(.horizontal, Theme.Spacing.discGutter)
            .background { Theme.Darkroom.panel.ignoresSafeArea(edges: .bottom) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
