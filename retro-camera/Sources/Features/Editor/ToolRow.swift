import SwiftUI

/// The editor's six tools. The chosen one sits on a lit shelf; a dot marks a tool in use.
struct ToolRow: View {
    let selected: EditorTool
    let recipe: EditRecipe
    let onSelect: (EditorTool) -> Void

    @Namespace private var shelf

    var body: some View {
        HStack(spacing: 0) {
            ForEach(EditorTool.allCases) { tool in
                let inUse = tool.isInUse(recipe)
                Button { onSelect(tool) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: tool.symbol)
                            .font(.system(size: 20, weight: .regular))
                            .frame(height: 26)
                            .overlay(alignment: .topTrailing) {
                                if inUse {
                                    Circle()
                                        .fill(Theme.Darkroom.accent)
                                        .frame(width: 7, height: 7)
                                        .offset(x: 7, y: -3)
                                }
                            }
                        Text(tool.title)
                            .font(Theme.Typeface.label)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(tool == selected ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background {
                        if tool == selected {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .fill(Theme.Darkroom.control)
                                .matchedGeometryEffect(id: "shelf", in: shelf)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityValue(inUse ? "In use" : "")
                .accessibilityAddTraits(tool == selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xxs)
        .background { Theme.Darkroom.panel.ignoresSafeArea(edges: .bottom) }
        .animation(Motion.quick, value: selected)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
