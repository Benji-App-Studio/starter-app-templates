import SwiftUI

/// The headline every onboarding step uses, centred on dusk. With a lead it is a statement: a plain
/// sans line over a large serif italic phrase ("How you breathe" / *shapes how you feel*). Without a
/// lead it is a question in bold sans. The detail sits under either in a quieter callout.
struct StepText: View {
    var lead = ""
    let emphasis: String
    var detail = ""

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                if lead.isEmpty {
                    Text(emphasis)
                        .font(Theme.Typeface.question)
                } else {
                    Text(lead)
                        .font(Theme.Typeface.statement)
                    Text(emphasis)
                        .font(Theme.Typeface.emphasis)
                }
            }
            .foregroundStyle(Theme.Dusk.ink)
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            if !detail.isEmpty {
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.Dusk.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .frame(maxWidth: 320)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
