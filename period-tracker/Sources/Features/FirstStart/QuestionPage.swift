import SwiftUI

/// One question under the sill.
struct QuestionPage<Content: View>: View {
    let title: String
    let note: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(title).font(Theme.Typeface.title).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    Text(note).font(Theme.Typeface.note).foregroundStyle(Theme.secondary).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.bottom, Theme.Spacing.xxs)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true)
    }
}

/// A number on a wheel.
struct NumberWheel: View {
    let name: String
    let values: [Int]
    let text: (Int) -> String
    @Binding var value: Int

    var body: some View {
        Picker(name, selection: $value) { ForEach(values, id: \.self) { Text(text($0)).font(Theme.Typeface.heading).foregroundStyle(Theme.ink).tag($0) } }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            .frame(height: 164)
            .clipped()
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
