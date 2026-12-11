import SwiftUI

/// The text of an article or lesson, with an optional button that leads into the app.
struct ReadingBody: View {
    let title: String
    let minutes: Int
    let paragraphs: [String]
    let action: LessonAction?

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var exporting = false
    @State private var reminders = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("\(minutes) min read")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.faint)
            ForEach(paragraphs, id: \.self) { paragraph in
                Text(paragraph)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(Theme.Spacing.xxs)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let action {
                PrimaryButton(title: action.title) { run(action) }
                    .padding(.top, Theme.Spacing.sm)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .sheet(isPresented: $exporting) { ExportSheet() }
        .navigationDestination(isPresented: $reminders) { RemindersView() }
    }

    private func run(_ action: LessonAction) {
        switch action {
        case .log: model.startLog()
        case .records: model.tab = .records
        case .reports: model.tab = .reports
        case .doctorReport: exporting = true
        case .reminders: reminders = true
        }
    }
}
