import SwiftUI

/// Coloring options: whether strokes stay inside the lines, and the tap gestures for undo.
struct CanvasOptionsSheet: View {
    let engine: CanvasEngine

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(onClose: { dismiss() })
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                GroupLabel("Coloring inside the lines")
                VStack(spacing: 0) {
                    ForEach(LineMode.allCases) { mode in
                        Button {
                            model.lineMode = mode
                            engine.lineMode = mode
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mode.title)
                                        .font(Theme.Typeface.body)
                                        .foregroundStyle(Theme.ink)
                                    Text(mode.detail)
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                                Spacer()
                                Image(systemName: "checkmark")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Theme.accent)
                                    .opacity(model.lineMode == mode ? 1 : 0)
                            }
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.primaryButton)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(model.lineMode == mode ? .isSelected : [])
                        if mode != LineMode.allCases.last {
                            Divider().padding(.leading, Theme.Spacing.md)
                        }
                    }
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))

                GroupLabel("Gestures")
                    .padding(.top, Theme.Spacing.md)
                Toggle("Enable two-finger undo", isOn: $model.twoFingerUndo)
                    .tint(Theme.accent)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                Text("Tap the page with two fingers to undo, three to redo.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .padding(.horizontal, Theme.Spacing.md)
            }
            .padding(Theme.Spacing.md)
            Spacer(minLength: 0)
        }
        .background(Theme.well)
        .animation(Motion.quick, value: model.lineMode)
        .sensoryFeedback(.selection, trigger: model.lineMode)
        .sensoryFeedback(.impact(weight: .light), trigger: model.twoFingerUndo)
        .presentationDetents([.height(400), .large])
        .presentationDragIndicator(.visible)
    }
}
