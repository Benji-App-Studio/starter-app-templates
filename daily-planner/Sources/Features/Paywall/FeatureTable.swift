import SwiftUI

/// Free vs Pro, one row per feature, laid out like the reference: no card, grey row text over
/// hairlines, a sunk Free column, outlined ticks in the app color and quiet crosses.
struct FeatureTable: View {
    private let column: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.xxs) {
                Spacer()
                Text("Free").frame(width: column)
                Text("Pro").frame(width: column)
            }
            .font(Theme.Typeface.subheadline)
            .foregroundStyle(Theme.secondary)
            .frame(minHeight: 36)
            ForEach(PaywallConfig.features) { feature in
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(feature.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: Theme.Spacing.xs)
                    mark(feature.free).frame(width: column)
                    mark(true).frame(width: column)
                }
                .frame(minHeight: 40)
                .overlay(alignment: .top) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(feature.title): \(feature.free ? "free and Pro" : "Pro only")")
            }
        }
        // The Free column sits on a soft sunk strip, top to bottom.
        .background(alignment: .trailing) {
            RoundedRectangle(cornerRadius: Theme.Radius.chip)
                .fill(Theme.sunk)
                .frame(width: column)
                .padding(.trailing, column + Theme.Spacing.xxs)
        }
    }

    private func mark(_ included: Bool) -> some View {
        Image(systemName: included ? "checkmark.circle" : "xmark")
            .font(included ? .title3 : .body.weight(.regular))
            .foregroundStyle(included ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted))
    }
}
