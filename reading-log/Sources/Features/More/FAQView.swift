import SwiftUI

/// "F.A.Q": questions and answers about the app.
struct FAQView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(FAQConfig.items, id: \.question) { item in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Label {
                            Text(item.question)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: "questionmark.circle.fill").foregroundStyle(Theme.accent)
                        }
                        Text(item.answer)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .card()
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("F.A.Q")
        .navigationBarTitleDisplayMode(.inline)
    }
}
