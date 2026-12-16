import SwiftUI

/// The row of tools under the page. The picked tool stands taller; tapping it again opens sizes.
/// Locked tools wear a small lock and open the paywall.
struct ToolTray: View {
    let controller: CanvasController
    let canUse: (DrawingTool) -> Bool
    let onLocked: (DrawingTool) -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(DrawingTool.allCases) { tool in
                ToolButton(tool: tool, controller: controller, isLocked: !canUse(tool), onLocked: onLocked)
            }
        }
        .frame(height: Theme.Size.toolTray)
        .padding(.horizontal, Theme.Spacing.xs)
        .sensoryFeedback(.selection, trigger: controller.tool)
    }
}
