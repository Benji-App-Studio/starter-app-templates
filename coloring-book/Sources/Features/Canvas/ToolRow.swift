import SwiftUI

/// The bottom row: colors on the left, the three tools in the middle, brush settings on the right.
struct ToolRow: View {
    let engine: CanvasEngine
    let activeSheet: CanvasSheet?
    let onColors: () -> Void
    let onBrush: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            icon("paintpalette", label: "Colors", isOn: activeSheet == .colors, action: onColors)
            Spacer()
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(CanvasTool.allCases) { tool in
                    icon(tool.symbol, label: tool.title, isOn: engine.tool == tool) {
                        engine.tool = tool
                    }
                    .accessibilityAddTraits(engine.tool == tool ? .isSelected : [])
                }
            }
            Spacer()
            icon("gearshape", label: "Brush settings", isOn: activeSheet == .brush, action: onBrush)
        }
        .padding(.horizontal, Theme.Spacing.md)
    }

    private func icon(_ systemImage: String, label: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.Size.toolIcon, weight: .medium))
                .symbolVariant(isOn ? .fill : .none)
                .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(isOn ? Theme.accentSoft : .clear, in: .circle)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityLabel(label)
    }
}
