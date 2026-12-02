import SwiftUI

/// The six plans as glass chips in a row that scrolls to the screen edge.
struct ProtocolPicker: View {
    let selection: String
    /// Leading and trailing inset of the row; zero inside a Form row, which is inset already.
    var inset: CGFloat = Theme.Spacing.gutter
    let onSelect: (FastingProtocol) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(FastingProtocol.all) { plan in
                        ProtocolChip(plan: plan, isSelected: plan.id == selection) {
                            select(plan)
                        }
                    }
                }
            }
            .padding(.horizontal, inset)
            .padding(.vertical, Theme.Spacing.xxs)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func select(_ plan: FastingProtocol) {
        guard plan.id != selection else { return }
        onSelect(plan)
    }
}
