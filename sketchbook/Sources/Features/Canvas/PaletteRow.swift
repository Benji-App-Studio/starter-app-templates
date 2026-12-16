import SwiftUI

/// Swatches under the page, one palette per page of the row. Tap picks; double-tap opens the mixer
/// to change that swatch. Plus adds a palette of your own, trash removes it.
struct PaletteRow: View {
    let controller: CanvasController
    let canCustomize: Bool
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model
    @State private var paletteID: String?
    @State private var editing: SwatchRef?
    @State private var confirmsDelete = false

    private var current: Palette? {
        model.palettes.first { $0.id == paletteID } ?? model.palettes.first
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            iconButton("plus", label: "New palette") {
                if canCustomize { addPalette() } else { onLocked() }
            }
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(model.palettes) { palette in
                        swatches(palette)
                            .containerRelativeFrame(.horizontal)
                            .id(palette.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $paletteID)
            .padding(.horizontal, Theme.Spacing.xxs)
            .background(Theme.studioWell, in: .capsule)
            iconButton("trash", label: "Delete palette") { confirmsDelete = true }
                .disabled(current?.isBuiltIn ?? true)
                .opacity(current?.isBuiltIn ?? true ? 0.35 : 1)
        }
        .frame(height: Theme.Size.tap)
        .padding(.horizontal, Theme.Spacing.xs)
        .sensoryFeedback(.selection, trigger: controller.color)
        .sheet(item: $editing) { ref in
            ColorMixerSheet(initial: ref.color) { color in
                replace(ref, with: color)
            }
            .presentationDetents([.medium])
            .dynamicTypeSize(...Theme.typeLimit)
        }
        .confirmationDialog("Delete \(current?.name ?? "this palette")?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete palette", role: .destructive) { deleteCurrent() }
        }
        .onAppear { if paletteID == nil { paletteID = model.palettes.first?.id } }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Colours, \(current?.name ?? "")")
    }

    private func swatches(_ palette: Palette) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(palette.colors.enumerated()), id: \.offset) { offset, hex in
                let isSelected = controller.color == hex && controller.tool.usesColor
                // Nine swatches share the row, so each shrinks to its slot on narrow phones.
                Circle()
                    .fill(Color(hex: hex))
                    .overlay { Circle().strokeBorder(Color.white.opacity(0.18)) }
                    .padding(3)
                    .overlay {
                        Circle().strokeBorder(Theme.studioInk, lineWidth: isSelected ? 2.5 : 0)
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: Theme.Size.swatch + 6)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                    .contentShape(.rect)
                    .onTapGesture(count: 2) { edit(palette, offset, hex) }
                    .onTapGesture { controller.pick(hex) }
                    .animation(Motion.quick, value: isSelected)
                    .accessibilityElement()
                    .accessibilityLabel(ColorName.describe(hex))
                    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction { controller.pick(hex) }
                    .accessibilityAction(named: "Mix this colour") { edit(palette, offset, hex) }
            }
        }
    }

    private func iconButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.studioInk)
                .frame(width: 36, height: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func edit(_ palette: Palette, _ offset: Int, _ hex: UInt32) {
        guard canCustomize else {
            onLocked()
            return
        }
        editing = SwatchRef(paletteID: palette.id, index: offset, color: hex)
    }

    private func replace(_ ref: SwatchRef, with color: UInt32) {
        guard let paletteIndex = model.palettes.firstIndex(where: { $0.id == ref.paletteID }),
              model.palettes[paletteIndex].colors.indices.contains(ref.index) else { return }
        model.palettes[paletteIndex].colors[ref.index] = color
        controller.pick(color)
    }

    private func addPalette() {
        let count = model.palettes.filter { !$0.isBuiltIn }.count + 1
        let palette = Palette(id: UUID().uuidString, name: "My palette \(count)", colors: ColorName.shades(of: controller.color), isBuiltIn: false)
        model.palettes.append(palette)
        withAnimation(Motion.step) { paletteID = palette.id }
    }

    private func deleteCurrent() {
        guard let current, !current.isBuiltIn else { return }
        let index = model.palettes.firstIndex { $0.id == current.id } ?? 0
        model.palettes.removeAll { $0.id == current.id }
        withAnimation(Motion.step) { paletteID = model.palettes[max(0, index - 1)].id }
    }
}
