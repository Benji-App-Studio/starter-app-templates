import SwiftUI

/// "Request a new feature": write the idea, then send it by email.
struct FeatureRequestSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var text = ""
    @State private var notice: Notice?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Image("art-bulb")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.spot + 16)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text("We want to make \(AppConfig.name) better for you!")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                TextField("What would you like to see?", text: $text, axis: .vertical)
                    .lineLimit(5...10)
                    .card(padding: Theme.Spacing.md, radius: Theme.Radius.control)
                Spacer()
                PrimaryButton(title: "Send by email", isEnabled: !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                              action: send)
            }
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .noticeAlert($notice)
        }
    }

    private func send() {
        guard let url = MailLink.make(subject: "\(AppConfig.name) feature request", body: text) else { return }
        openURL(url) { accepted in
            if accepted { dismiss() } else { notice = MailLink.unavailable }
        }
    }
}
