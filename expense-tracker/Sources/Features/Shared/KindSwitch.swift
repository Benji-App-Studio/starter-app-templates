import SwiftUI

/// A few choices next to each other on one strip; the paper under the chosen one slides along.
struct KindSwitch<Option: Hashable & Identifiable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var paper

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { option in
                let isOn = option == selection
                Button {
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { selection = option }
                } label: {
                    Text(title(option))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                        .background {
                            if isOn {
                                Capsule().fill(Theme.picked)
                                    .shadow(color: Theme.shadow.opacity(0.5), radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "paper", in: paper)
                                    .padding(3)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .background(Theme.fill, in: .capsule)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .sensoryFeedback(.selection, trigger: selection) { _, _ in model.haptics }
    }
}
