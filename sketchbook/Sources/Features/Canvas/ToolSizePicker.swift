import SwiftUI

/// Small, medium, large for the picked tool.
struct ToolSizePicker: View {
    let tool: DrawingTool
    let selected: ToolSize
    let color: Color
    let onPick: (ToolSize) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(tool.title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(ToolSize.allCases) { size in
                    Button { onPick(size) } label: {
                        VStack(spacing: Theme.Spacing.xxs) {
                            Circle()
                                .fill(tool.usesColor ? color : Theme.ink)
                                .frame(width: size.dot, height: size.dot)
                                .frame(height: 24)
                            Text(size.title)
                                .font(Theme.Typeface.small)
                                .foregroundStyle(Theme.ink)
                        }
                        .frame(minWidth: 60, minHeight: Theme.Size.tap + 12)
                        .background(size == selected ? Theme.raised : .clear, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(size == selected ? Theme.accent : .clear, lineWidth: 1.5)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(size.title)
                    .accessibilityAddTraits(size == selected ? .isSelected : [])
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .sensoryFeedback(.selection, trigger: selected)
    }
}
