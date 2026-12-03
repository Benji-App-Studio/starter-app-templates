import SwiftUI

/// A storybook switch: a cream track that turns sage when on, a plum-outlined knob.
struct InkToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        InkToggle(configuration: configuration)
    }
}

/// The switch itself. A light tap of haptics per flip the user makes: counted on the tap, so a
/// switch the app turns back (strict focus without Pro) never plays twice.
private struct InkToggle: View {
    let configuration: ToggleStyleConfiguration
    @State private var flips = 0

    var body: some View {
        Button {
            configuration.isOn.toggle()
            flips += 1
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
                track(isOn: configuration.isOn)
            }
            .frame(minHeight: Theme.Size.hit)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }

    private func track(isOn: Bool) -> some View {
        Capsule()
            .fill(isOn ? Theme.sage : Theme.creamDeep)
            .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(Theme.cream)
                    .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                    .padding(Theme.Spacing.xxs)
            }
            .frame(width: Theme.Size.toggle.width, height: Theme.Size.toggle.height)
            .animation(Motion.quick, value: isOn)
    }
}

extension ToggleStyle where Self == InkToggleStyle {
    static var ink: InkToggleStyle { InkToggleStyle() }
}
