import SwiftUI

/// Close and coloring options on the left; undo, redo and the menu on the right.
struct CanvasTopBar: View {
    let engine: CanvasEngine
    let activeSheet: CanvasSheet?
    let onClose: () -> Void
    let onOptions: () -> Void
    let onUndo: () -> Void
    let onMenu: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            icon("xmark", label: "Close", action: onClose)
            icon("slider.horizontal.3", label: "Coloring options", isOn: activeSheet == .options, action: onOptions)
            Spacer()
            icon("arrow.uturn.backward", label: "Undo", isEnabled: engine.canUndo, action: onUndo)
            icon("arrow.uturn.forward", label: "Redo", isEnabled: engine.canRedo) { engine.redo() }
            icon("ellipsis", label: "More", isOn: activeSheet == .menu, action: onMenu)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(height: Theme.Size.primaryButton)
        .background(Theme.background)
    }

    private func icon(_ systemImage: String, label: String, isOn: Bool = false, isEnabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: Theme.Size.toolIcon, weight: .medium))
                .foregroundStyle(isOn ? Theme.accent : Theme.ink)
                .opacity(isEnabled ? 1 : 0.28)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .animation(Motion.quick, value: isEnabled)
        .accessibilityLabel(label)
    }
}
