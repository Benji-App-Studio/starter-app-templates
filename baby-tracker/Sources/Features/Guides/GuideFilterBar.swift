import SwiftUI

/// All / Feeding / Sleep / You as serif words; the chosen one is underlined and the line slides between them.
struct GuideFilterBar: View {
    @Binding var selection: GuideCategory?
    @Namespace private var underline

    private var options: [(GuideCategory?, String)] {
        [(nil, "All")] + GuideCategory.allCases.map { (Optional($0), $0.title) }
    }

    var body: some View {
        ScrollView(.horizontal) {
            bar
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var bar: some View {
        HStack(spacing: Theme.Spacing.lg) {
            ForEach(options, id: \.1) { option, title in
                let isSelected = option == selection
                Button {
                    withAnimation(Motion.quick) { selection = option }
                } label: {
                    Text(title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(isSelected ? Theme.ink : Theme.secondary)
                        .padding(.bottom, 6)
                        .overlay(alignment: .bottom) {
                            if isSelected {
                                Rectangle()
                                    .fill(Theme.ink)
                                    .frame(height: 1.5)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                        .frame(minHeight: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
