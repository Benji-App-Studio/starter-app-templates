import SwiftUI

/// The five faces in a row, awful to great. One tap picks; with a selection the others step back.
struct MoodFaces: View {
    var selected: Int?
    let pick: (Int) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Mood.allCases) { mood in
                let isOn = selected == mood.rawValue
                Button { pick(mood.rawValue) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(mood.image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: Theme.Size.moodPick)
                            .scaleEffect(isOn ? 1.14 : 1)
                            .zoomSource(ActivitySheet.face(mood.rawValue))
                        Text(mood.word)
                            .font(Theme.Typeface.tiny.weight(isOn ? .bold : .medium))
                            .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .opacity(selected == nil || isOn ? 1 : 0.45)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(mood.word)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .animation(Motion.quick, value: selected)
        .sensoryFeedback(.selection, trigger: selected)
    }
}
