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
                tile(id: "girl", title: "Girl", glyph: "\u{2640}\u{FE0E}")
                tile(id: "boy", title: "Boy", glyph: "\u{2642}\u{FE0E}")
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: selection != nil, action: onNext)
        }
        .onAppear { selection = model.answer(DogProfile.Key.gender) }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tile(id: String, title: String, glyph: String) -> some View {
        let isSelected = selection == id
        return Button {
            selection = id
            model.setAnswer(id, for: DogProfile.Key.gender)
        } label: {
            VStack(spacing: Theme.Spacing.sm) {
                Text(glyph)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.genderTile)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .overlay(alignment: .topTrailing) {
                CheckMark(isOn: isSelected).padding(Theme.Spacing.sm)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
