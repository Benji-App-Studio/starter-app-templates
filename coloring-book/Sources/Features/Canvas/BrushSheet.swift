import SwiftUI

/// Pick a brush and set how wide and how see-through it paints. Brushes picked in onboarding come
/// first; the ones that need the subscription carry a lock.
struct BrushSheet: View {
    let engine: CanvasEngine

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showsPaywall = false

    private var brushes: [BrushKind] {
        let picks = model.choices(OnboardingConfig.brushQuestionID)
        let free = BrushKind.allCases.filter(\.isFree)
        let picked = BrushKind.premium.filter { picks.contains($0.rawValue) }
        return free + picked + BrushKind.premium.filter { !picked.contains($0) }
    }

    var body: some View {
        @Bindable var engine = engine
        VStack(spacing: 0) {
            SheetHeader(title: "Brush", onClose: { dismiss() })
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        slider("Brush Opacity", value: $engine.brushOpacity, range: 0.1...1)
                        Divider().padding(.leading, Theme.Spacing.md)
                        slider("Brush Size", value: $engine.brushSize, range: 0...1)
                    }
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
                        ForEach(brushes) { kind in
                            BrushTile(
                                kind: kind,
                                paint: engine.color,
                                isSelected: engine.brush == kind,
                                isLocked: !model.canUse(kind)
                            ) {
                                if model.canUse(kind) {
                                    engine.pick(kind)
                                    engine.tool = .brush
                                } else {
                                    showsPaywall = true
                                }
                            }
                        }
                    }
                }
                .padding(Theme.Spacing.md)
            }
        }
        .background(Theme.well)
        .presentationDetents([.fraction(0.56), .large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.selection, trigger: engine.brush)
        .paywallCover($showsPaywall)
    }

    /// A label, the slider, and the value as a percentage so a change can be read, not guessed.
    private func slider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        let percent = Int((value.wrappedValue * 100).rounded())
        return HStack(spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .frame(minWidth: 110, alignment: .leading)
            Slider(value: value, in: range)
                .tint(Theme.accent)
                .accessibilityLabel(title)
                .accessibilityValue("\(percent) percent")
            Text("\(percent)%")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(percent)))
                .frame(minWidth: 44, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.primaryButton)
    }
}
