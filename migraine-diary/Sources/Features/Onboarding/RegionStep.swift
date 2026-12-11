import SwiftUI

/// Where the person lives (only for medication names) and the agreements.
struct RegionStep: View {
    @Binding var region: Region?
    @Binding var consents: Consents
    let onContinue: () -> Void

    @Environment(\.openURL) private var openURL
    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        StepScaffold {
            StepHeader(title: "Where do you live?",
                       subtitle: "So medicine names in your lists match what is on the box.")
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(Region.allCases) { option in
                    ChoiceTile(title: option.title, symbol: option.symbol, isSelected: region == option) {
                        region = option
                    }
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ConsentRow(isOn: consents.all, toggle: { consents.setAll(!consents.all) }) {
                    Text("Agree to all").font(Theme.Typeface.headline)
                }
                Divider().overlay(Theme.hairline)
                ConsentRow(isOn: consents.terms, required: true, toggle: { consents.terms.toggle() }) {
                    Text("I agree to the [Terms of Use](terms) and [Privacy Policy](privacy).")
                        .environment(\.openURL, OpenURLAction { url in
                            openURL(url.absoluteString == "terms" ? AppConfig.termsURL : AppConfig.privacyURL)
                            return .handled
                        })
                }
                ConsentRow(isOn: consents.age, required: true, toggle: { consents.age.toggle() }) {
                    Text("I am 16 or older.")
                }
                ConsentRow(isOn: consents.closeReminder, toggle: { consents.closeReminder.toggle() }) {
                    Text("Remind me to close a record that is still open.")
                }
            }
            .card()
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: region != nil && consents.requiredMet, action: onContinue)
        }
        .sensoryFeedback(.selection, trigger: region)
        .sensoryFeedback(.selection, trigger: consents)
    }
}
