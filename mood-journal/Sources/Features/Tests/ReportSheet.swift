import SwiftUI

/// "Error report": what's wrong with a question, sent by email with the test and question filled in.
struct ReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let test: TestDefinition
    let question: String
    @State private var issue: String?
    @State private var details = ""
    @State private var notice: Notice?

    private let issues = ["Typos", "Grammar mistakes", "Unclear wording", "Other issues"]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("“\(question)”")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(issues, id: \.self) { item in
                        Chip(title: item, isOn: issue == item) { issue = item }
                    }
                }
                TextField("Tell us more (optional)", text: $details, axis: .vertical)
                    .lineLimit(4...8)
                    .card(padding: Theme.Spacing.md, radius: Theme.Radius.control)
                Spacer()
                PrimaryButton(title: "Send by email", isEnabled: issue != nil, action: send)
            }
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationTitle("Error report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .noticeAlert($notice)
        }
        .presentationDetents([.medium, .large])
    }

    private func send() {
        let body = "Test: \(test.title)\nQuestion: \(question)\nIssue: \(issue ?? "")\n\n\(details)"
        guard let url = MailLink.make(subject: "\(AppConfig.name) question report", body: body) else { return }
        openURL(url) { accepted in
            if accepted { dismiss() } else { notice = MailLink.unavailable }
        }
    }
}
