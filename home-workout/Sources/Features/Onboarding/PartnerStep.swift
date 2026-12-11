import SwiftUI

/// Step 3: who shows the moves and talks you through them.
struct PartnerStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        StepScroll {
            StepTitle(title: "Pick your workout partner", subtitle: "They demonstrate every move and coach you out loud.")
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
            layout {
                ForEach(Partner.allCases) { partner in
                    card(partner)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .sensoryFeedback(.selection, trigger: model.partner)
    }

    private func card(_ partner: Partner) -> some View {
        let isOn = model.partner == partner
        return Button { model.partner = partner } label: {
            VStack(spacing: Theme.Spacing.sm) {
                PartnerArt(partner: partner, pose: "ready")
                    .frame(height: 200)
                HStack {
                    Text(partner.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                    CheckMark(isOn: isOn)
                }
                Text(partner.intro)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(isOn ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? Theme.Stroke.selected : 1)
            }
            .animation(Motion.quick, value: isOn)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}
