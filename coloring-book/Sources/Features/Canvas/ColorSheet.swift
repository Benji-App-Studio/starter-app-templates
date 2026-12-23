import SwiftData
import SwiftUI

/// Everything about color in one sheet: bundled palettes, the person's own, a wheel with a hex
/// field and an eyedropper, and the color of the line work.
struct ColorSheet: View {
    let engine: CanvasEngine
    /// The color the canvas paints with, before the shade slider.
    @Binding var base: Paint
    /// Called when the eyedropper is tapped: the sheet closes and the next tap on the page samples.
    let onEyedropper: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CustomPalette.createdAt, order: .reverse) private var custom: [CustomPalette]
    @State private var tab = ColorTab.palettes
    @State private var buildsPalette = false
    @State private var asksHex = false
    @State private var hexText = ""
    @State private var renaming: CustomPalette?
    @State private var asksName = false
    @State private var newName = ""

    /// Quiz picks first, then the rest in their listed order.
    private var bundled: [ColorPalette] {
        let picks = model.choices(OnboardingConfig.paletteQuestionID)
        let first = PaletteConfig.palettes.filter { $0.id == PaletteConfig.defaultID || picks.contains($0.id) }
        return first + PaletteConfig.palettes.filter { !first.contains($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(onClose: { dismiss() })
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    switch tab {
                    case .palettes:
                        recents
                        newPaletteButton
                        ForEach(bundled) { palette in
                            card(palette)
                        }
                    case .mine:
                        recents
                        newPaletteButton
                        if custom.isEmpty {
                            emptyMine
                        }
                        ForEach(custom) { row in
                            card(row.palette)
                                .overlay(alignment: .bottomTrailing) { paletteMenu(row) }
                        }
                    case .wheel:
                        wheel(for: $base)
                        recents
                    case .outline:
                        wheel(for: Bindable(engine).outline)
                        HStack(spacing: Theme.Spacing.md) {
                            ForEach([Paint.black, Paint.white]) { paint in
                                Button {
                                    engine.outline = paint
                                } label: {
                                    SwatchDot(paint: paint, isSelected: engine.outline == paint, size: 34)
                                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityLabel(paint == .black ? "Black lines" : "White lines")
                            }
                        }
                        Text("Changes the color of the line work on this page.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
            }
            tabs
        }
        .background(Theme.well)
        .presentationDetents([.fraction(0.56), .large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.selection, trigger: tab)
        .sensoryFeedback(.selection, trigger: base)
        .sheet(isPresented: $buildsPalette) {
            NewPaletteSheet(start: base)
        }
        .alert("Enter a hex color", isPresented: $asksHex) {
            TextField("#E4572E", text: $hexText)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
            Button("Cancel", role: .cancel) {}
            Button("Use") {
                if let paint = Paint(hexString: hexText) {
                    if tab == .outline { engine.outline = paint } else { base = paint }
                }
            }
        } message: {
            Text("Six letters or digits, like E4572E.")
        }
        .alert("Rename palette", isPresented: $asksName) {
            TextField("Name", text: $newName)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                let trimmed = newName.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { renaming?.name = trimmed }
            }
        }
    }

    private var recents: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if model.recentColors.isEmpty {
                Text("Colors you use show up here")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: 36)
            } else {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(model.recentColors) { paint in
                        Button {
                            base = paint
                        } label: {
                            SwatchDot(paint: paint, isSelected: paint == base)
                                .frame(minHeight: 36)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Recent color \(paint.hexString)")
                    }
                }
            }
            Text("Recent Colors")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }

    private var newPaletteButton: some View {
        Button {
            buildsPalette = true
        } label: {
            Label("New Palette", systemImage: "plus.square")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
    }

    private var emptyMine: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "paintpalette")
                .font(.title)
                .foregroundStyle(Theme.muted)
            Text("Palettes you build are kept here.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }

    private func card(_ palette: ColorPalette) -> some View {
        PaletteCard(
            palette: palette,
            isActive: model.activePaletteID == palette.id,
            selected: base,
            onPick: { paint in
                model.activePaletteID = palette.id
                base = paint
            },
            onActivate: { model.activePaletteID = palette.id }
        )
    }

    private func paletteMenu(_ row: CustomPalette) -> some View {
        Menu {
            Button("Rename", systemImage: "pencil") {
                newName = row.name
                renaming = row
                asksName = true
            }
            Button("Delete", systemImage: "trash", role: .destructive) {
                if model.activePaletteID == row.palette.id { model.activePaletteID = PaletteConfig.defaultID }
                context.delete(row)
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
        .accessibilityLabel("\(row.name) options")
    }

    /// The hex and eyedropper buttons sit beside the color bar, above the wheel, so they are in
    /// view at the sheet's half height.
    private func wheel(for paint: Binding<Paint>) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.md) {
                CircleButton(systemImage: "number", label: "Enter a hex color") {
                    hexText = paint.wrappedValue.hexString
                    asksHex = true
                }
                Capsule()
                    .fill(paint.wrappedValue.color)
                    .overlay { Capsule().strokeBorder(Theme.hairline) }
                    .frame(height: 18)
                    .accessibilityHidden(true)
                CircleButton(systemImage: "eyedropper", label: "Pick a color from the page", action: onEyedropper)
                    .opacity(tab == .wheel ? 1 : 0)
                    .disabled(tab != .wheel)
                    .accessibilityHidden(tab != .wheel)
            }
            .frame(width: 232)
            ColorWheel(paint: paint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(ColorTab.allCases) { item in
                Button {
                    tab = item
                } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: item.symbol)
                            .font(.system(size: Theme.Size.toolIcon))
                            .symbolVariant(tab == item ? .fill : .none)
                        Text(item.title)
                            .font(Theme.Typeface.kicker)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(tab == item ? Theme.accent : Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.background)
        .animation(Motion.quick, value: tab)
    }
}
