import SwiftUI

/// Weight and Nutrition as two text tabs with a sliding underline under the chosen one.
struct ProfileTabs: View {
    @Binding var selection: ProfileSection
    @Namespace private var underline
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ProfileSection.allCases) { item in
                let isOn = item == selection
                Button {
                    withAnimation(reduceMotion ? nil : Motion.quick) { selection = item }
                } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(item.rawValue)
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(isOn ? Theme.ink : Theme.muted)
                        ZStack {
                            Capsule().fill(.clear).frame(height: 3)
                            if isOn {
                                Capsule()
                                    .fill(Theme.button)
                                    .frame(width: 110, height: 3)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.hairline).frame(height: 1)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
