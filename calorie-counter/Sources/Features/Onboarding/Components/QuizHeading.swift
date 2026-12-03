import SwiftUI

/// The optional lead-in line, then the question in the rounded face.
struct QuizHeading: View {
    var lead: String?
    let title: String
    var serifLead = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if let lead {
                Text(lead)
                    .font(serifLead ? Theme.Typeface.display : Theme.Typeface.question)
                    .foregroundStyle(serifLead ? Theme.ink : Theme.body)
            }
            Text(title)
                .font(Theme.Typeface.question)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
