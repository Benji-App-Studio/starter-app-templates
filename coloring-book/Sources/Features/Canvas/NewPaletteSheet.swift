import SwiftData
import SwiftUI

/// Build a palette in two steps: add colors from the wheel, then name it.
struct NewPaletteSheet: View {
    let start: Paint

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var paint = Paint.black
    @State private var paints: [Paint] = []
    @State private var isNaming = false
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    private let limit = 9

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Button(isNaming ? "Back" : "Cancel") {
                    if isNaming { isNaming = false } else { dismiss() }
                }
                Spacer()
                Text(isNaming ? "Name Your Palette" : "New Color Palette")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Button(isNaming ? "Done" : "Next") {
                    if isNaming { save() } else { isNaming = true }
                }
                .fontWeight(.semibold)
                .disabled(isNaming ? name.trimmingCharacters(in: .whitespaces).isEmpty : paints.count < 2)
            }
            .frame(minHeight: Theme.Size.tap)

            strip

            if isNaming {
                TextField("Palette name", text: $name)
                    .font(Theme.Typeface.title)
                    .multilineTextAlignment(.center)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .onSubmit(save)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    .onAppear { nameFocused = true }
                Spacer()
            } else {
                VStack(spacing: Theme.Spacing.lg) {
                    ColorWheel(paint: $paint)
                    PillButton(title: paints.count >= limit ? "Palette is full" : "Add this color", systemImage: "plus", isEnabled: paints.count < limit && !paints.contains(paint)) {
                        paints.append(paint)
                    }
                    Text(paints.count < 2 ? "Add at least two colors. Tap a color in the row to remove it." : "Tap a color in the row to remove it.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                Spacer(minLength: 0)
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .animation(Motion.step, value: isNaming)
        .animation(Motion.quick, value: paints)
        .sensoryFeedback(.impact(weight: .light), trigger: paints.count)
        .onAppear { paint = start }
        .presentationDetents([.large])
    }

    private var strip: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(paints) { item in
                Button {
                    if !isNaming { paints.removeAll { $0 == item } }
                } label: {
                    SwatchDot(paint: item)
                }
                .buttonStyle(PressStyle())
                .transition(.scale(scale: 0.6).combined(with: .opacity))
                .accessibilityLabel("Remove \(item.hexString)")
            }
            if paints.isEmpty {
                Text("Your colors will line up here")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, paints.count >= 2 else { return }
        let row = CustomPalette(name: trimmed, paints: paints)
        context.insert(row)
        try? context.save()
        model.activePaletteID = row.palette.id
        dismiss()
    }
}
