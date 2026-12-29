import SwiftUI

/// A row of ink-outlined tabs in one cream capsule; the picked one fills with honey.
struct InkSegments<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                Button { selection = option.value } label: {
                    Text(option.title)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.fit)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                        .background {
                            if selection == option.value {
                                Capsule()
                                    .fill(Theme.honey)
                                    .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option.value ? .isSelected : [])
            }
        }
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
