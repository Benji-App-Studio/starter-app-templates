import SwiftUI

/// How strong a picked concern is today: Mild, Moderate or Severe.
struct SeverityRow: View {
    let title: String
    let level: Int
    let onChange: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(DiaryConfig.severity.indices, id: \.self) { index in
                    Button { onChange(index) } label: {
                        Text(DiaryConfig.severity[index])
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(index == level ? Theme.onAccent : Theme.muted)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .background(index == level ? Theme.accent : Theme.surface, in: .capsule)
                            .contentShape(.capsule)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(index == level ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: level)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title) severity")
    }
}
