import SwiftUI

/// Free vs Pro, one row per feature.
struct FeatureTable: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text("Free")
                    .frame(width: 56)
                Text("Pro")
                    .foregroundStyle(.tint)
                    .frame(width: 56)
            }
            .font(Theme.Typeface.caption.weight(.bold))
            .foregroundStyle(Theme.muted)
            .padding(.bottom, Theme.Spacing.xs)
            ForEach(PaywallConfig.features) { feature in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: feature.symbol)
                        .foregroundStyle(.tint)
                        .frame(width: 24)
                    Text(feature.title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    mark(feature.free).frame(width: 56)
                    mark(true).frame(width: 56)
                }
                .frame(minHeight: Theme.Size.target)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(feature.title): \(feature.free ? "free and Pro" : "Pro only")")
            }
        }
        .card()
    }

    private func mark(_ included: Bool) -> some View {
        Image(systemName: included ? "checkmark.circle.fill" : "xmark")
            .font(included ? .title3 : .footnote.weight(.bold))
            .foregroundStyle(included ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted))
    }
}
