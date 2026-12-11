import SwiftUI

/// One tool in the tray, with its own size popover.
struct ToolButton: View {
    let tool: DrawingTool
    let controller: CanvasController
    let isLocked: Bool
    let onLocked: (DrawingTool) -> Void
    @State private var showsSizes = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSelected: Bool { controller.tool == tool }

    var body: some View {
        Button {
            if isLocked {
                onLocked(tool)
            } else if isSelected, tool.hasSize {
                showsSizes = true
            } else {
                withAnimation(reduceMotion ? nil : Motion.quick) { controller.select(tool) }
            }
        } label: {
            ToolGlyph(tool: tool, color: Color(hex: controller.color))
                .frame(width: 30, height: 78)
                .offset(y: isSelected ? 4 : 26)
                .opacity(isLocked ? 0.5 : 1)
                .overlay(alignment: .bottom) {
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Theme.studioInk)
                            .padding(5)
                            .background(Theme.studioRaised, in: .circle)
                            .offset(y: -6)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 76)
                .clipped()
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tool.title)
        .accessibilityValue(isLocked ? "Locked, part of Pro" : (isSelected && tool.hasSize ? controller.size(for: tool).title : ""))
        .accessibilityHint(isSelected && tool.hasSize ? "Opens sizes" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .popover(isPresented: $showsSizes, arrowEdge: .bottom) {
            ToolSizePicker(tool: tool, selected: controller.size(for: tool), color: Color(hex: controller.color)) { size in
                controller.setSize(size, for: tool)
                showsSizes = false
            }
            .presentationCompactAdaptation(.popover)
        }
    }
}
