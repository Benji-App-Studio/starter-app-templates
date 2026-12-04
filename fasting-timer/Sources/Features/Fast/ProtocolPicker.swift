import SwiftUI

/// The plans as a horizontal row of chips, used in the fast editor.
struct ProtocolPicker: View {
    let selection: String
    var inset: CGFloat = Theme.Spacing.gutter
    let onSelect: (FastingProtocol) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(FastingProtocol.all) { plan in
                    Button { onSelect(plan) } label: {
                        Text(plan.id)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(plan.id == selection ? Theme.onAccent : Theme.ink)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .background(plan.id == selection ? Theme.accent : Theme.well, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(plan.id == selection ? .isSelected : [])
                }
            }
            .padding(.horizontal, inset)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
        .animation(Motion.quick, value: selection)
    }
}
