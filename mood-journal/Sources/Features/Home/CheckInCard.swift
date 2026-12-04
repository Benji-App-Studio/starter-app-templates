import SwiftUI

/// "What's been weighing on you?": leads to the overwhelm check-in. Takes the place of the
/// reference app's sponsored specialist card.
struct CheckInCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("\(model.displayName), what's been weighing on you?")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("A two-minute check-in to name it.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Button {
                    if let test = TestCatalog.test("overwhelm") { model.open(test) }
                } label: {
                    Text("Get Started")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onPlum)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.plum, in: .capsule)
                }
                .buttonStyle(PressStyle())
            }
            Image("pip-search")
                .resizable()
                .scaledToFit()
                .frame(width: 96)
                .accessibilityHidden(true)
        }
        .card(fill: Theme.plumTint)
    }
}
