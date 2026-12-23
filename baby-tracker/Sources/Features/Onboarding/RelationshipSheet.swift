import SwiftUI

/// The relationships as white serif rows on an opaque sheet, picked with a tap that closes it.
/// The sheet sizes itself to its rows so nothing from the screen below shows through.
struct RelationshipSheet: View {
    @Binding var selection: Relationship
    @Environment(\.dismiss) private var dismiss
    @State private var height: CGFloat = 480

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Relationship to baby")
                    .font(Theme.Typeface.sheetTitle)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.section)
                    .padding(.bottom, Theme.Spacing.lg)
                    .accessibilityAddTraits(.isHeader)
                Rectangle().fill(Theme.hairline).frame(height: 1)
                ForEach(Relationship.allCases) { relationship in
                    row(relationship)
                    Rectangle().fill(Theme.hairline).frame(height: 1)
                }
            }
            .padding(.bottom, Theme.Spacing.lg)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func row(_ relationship: Relationship) -> some View {
        let isOn = relationship == selection
        return Button {
            selection = relationship
            dismiss()
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Text(relationship.title)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title2.weight(.light))
                    .foregroundStyle(isOn ? Theme.accent : Theme.ink.opacity(0.6))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.row)
            .background(Theme.surface)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
    }
}
