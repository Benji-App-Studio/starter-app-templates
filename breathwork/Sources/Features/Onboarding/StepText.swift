import SwiftUI

/// The title and detail every statement step uses, centred, on dusk.
struct StepText: View {
    var lead = ""
    let emphasis: String
    var detail = ""

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            VStack(spacing: Theme.Spacing.xxs) {
                if !lead.isEmpty {
                    Text(lead)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.Dusk.secondary)
                }
                Text(emphasis)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.Dusk.ink)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            if !detail.isEmpty {
                Text(detail)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.Dusk.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
