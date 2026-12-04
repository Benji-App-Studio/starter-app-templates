import SwiftUI

/// "Featured today": a large card for the day's test.
struct FeaturedCard: View {
    let test: TestDefinition
    let open: (TestDefinition) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("FEATURED TODAY")
                .font(Theme.Typeface.tiny)
                .kerning(1)
                .foregroundStyle(Theme.accent)
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .accessibilityHidden(true)
            Text(test.title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(test.tags, id: \.self) { TagPill(text: $0) }
            }
            PrimaryButton(title: test.kind == .quiz ? "Take quiz" : "Take test") { open(test) }
        }
        .card()
    }
}
