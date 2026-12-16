import SwiftUI

/// "Your dog is:" as two big tiles, Girl and Boy.
struct GenderStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selection: String?

    var body: some View {
        StepScaffold(title: title) {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                tile(id: "girl", title: "Girl", glyph: "\u{2640}\u{FE0E}", tint: Theme.accent)
                tile(id: "boy", title: "Boy", glyph: "\u{2642}\u{FE0E}", tint: Theme.skyInk)
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: selection != nil, showsChevron: true, action: onNext)
        }
        .onAppear { selection = model.answer(DogProfile.Key.gender) }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tile(id: String, title: String, glyph: String, tint: Color) -> some View {
        let isSelected = selection == id
        return Button {
            selection = id
            model.setAnswer(id, for: DogProfile.Key.gender)
        } label: {
            VStack(spacing: Theme.Spacing.md) {
                Text(glyph)
                    .font(.system(size: Theme.Size.genderGlyph, weight: .bold, design: .rounded))
                    .foregroundStyle(tint)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
            }
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.genderTile)
            .selectableSurface(isSelected: isSelected, cornerRadius: Theme.Radius.row)
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
