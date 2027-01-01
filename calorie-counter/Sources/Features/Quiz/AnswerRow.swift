import SwiftUI

/// One answer. Picking it takes a bite out of its corner.
struct AnswerRow: View {
    let option: QuizOption
    let isPicked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(option.label)
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(Theme.ink)
                if let detail = option.detail {
                    Text(detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.xl + Theme.Spacing.xxs)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.option, alignment: .leading)
            .pickable(isPicked)
        }
        .buttonStyle(.press)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}
