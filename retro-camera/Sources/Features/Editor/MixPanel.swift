import SwiftData
import SwiftUI

/// Apply a saved look in one tap, or keep the current one as a mix. Saving mixes is Pro.
struct MixPanel: View {
    @Binding var recipe: EditRecipe
    let entitled: Bool
    let showPaywall: () -> Void

    @Environment(\.modelContext) private var context
    @Query(sort: \Mix.createdAt, order: .reverse) private var mine: [Mix]
    @State private var naming = false
    @State private var name = ""
    @State private var savedCount = 0

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                Button(action: startSave) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: entitled ? "plus" : "lock.fill")
                            .font(.title3)
                            .frame(width: 88, height: 60)
                            .background(Theme.Darkroom.control, in: .rect(cornerRadius: Theme.Radius.control))
                        Text("Save as mix").font(Theme.Typeface.label)
                    }
                    .foregroundStyle(Theme.Darkroom.ink)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(entitled ? "Save as mix" : "Save as mix, needs Pro")

                ForEach(mine) { mix in
                    chip(name: mix.name, recipe: mix.recipe)
                }
                ForEach(MixCatalog.all) { mix in
                    chip(name: mix.name, recipe: mix.recipe)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.sm)
        }
        .scrollIndicators(.hidden)
        .alert("Name this mix", isPresented: $naming) {
            TextField("Summer roll", text: $name)
            Button("Cancel", role: .cancel) {}
            Button("Save", action: save)
        } message: {
            Text("It keeps the film, adjustments, light, frame and crop.")
        }
        .sensoryFeedback(.success, trigger: savedCount)
    }

    private func chip(name: String, recipe mixRecipe: EditRecipe) -> some View {
        let isOn = recipe == mixRecipe
        return Button { recipe = mixRecipe } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(mixRecipe.preset.name)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.Darkroom.ink)
                    Text(detail(mixRecipe))
                        .font(.caption2)
                        .foregroundStyle(Theme.Darkroom.secondary)
                }
                .lineLimit(1)
                .padding(Theme.Spacing.xs)
                .frame(width: 120, height: 60, alignment: .topLeading)
                .background(Theme.Darkroom.panel, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .stroke(isOn ? Theme.Darkroom.accent : Theme.Darkroom.control, lineWidth: isOn ? 1.5 : 1)
                )
                .overlay(alignment: .topTrailing) {
                    if mixRecipe.needsPro && !entitled { ProBadge().offset(x: 4, y: -4) }
                }
                Text(name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(isOn ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                    .lineLimit(1)
                    .frame(width: 120, alignment: .leading)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(name)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func detail(_ recipe: EditRecipe) -> String {
        [recipe.light == .none ? nil : recipe.light.title,
         recipe.frame == .none ? nil : recipe.frame.title,
         recipe.crop == .original ? nil : recipe.crop.title]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    private func startSave() {
        guard entitled else {
            showPaywall()
            return
        }
        name = ""
        naming = true
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        context.insert(Mix(name: trimmed.isEmpty ? recipe.preset.name : trimmed, recipe: recipe))
        try? context.save()
        savedCount += 1
    }
}
