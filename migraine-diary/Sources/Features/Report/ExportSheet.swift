import SwiftData
import SwiftUI

/// Picks the period and what to include, makes the PDF on the phone, then previews and shares it.
struct ExportSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Attack.start) private var attacks: [Attack]
    @State private var options = ReportOptions()
    @State private var file: URL?
    @State private var making = false
    @State private var notice: Notice?

    var body: some View {
        NavigationStack {
            Group {
                if let file {
                    ReportPreview(url: file)
                        .transition(.opacity)
                } else {
                    form
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(file == nil ? "Report for your doctor" : "Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(file == nil ? "Cancel" : "Done") { dismiss() }
                }
                if let file {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: file) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
            .noticeAlert($notice)
            .motion(Motion.screen, value: file)
            .sensoryFeedback(.success, trigger: file) { _, new in new != nil }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ArtPlate(name: "program-appointment", height: Theme.Size.cover, contentMode: .fill)
                Text("A one-page summary with charts, then every record in the period. Made on this iPhone; it leaves only when you share it.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Period")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Theme.Spacing.xs) { rangeChips }
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.xs),
                                            GridItem(.flexible(), spacing: Theme.Spacing.xs)],
                                  spacing: Theme.Spacing.xs) { rangeChips }
                        VStack(spacing: Theme.Spacing.xs) { rangeChips }
                    }
                    if options.range == .custom {
                        DatePicker("From", selection: $options.customStart, in: ...Date.now, displayedComponents: .date)
                        DatePicker("To", selection: $options.customEnd, in: ...Date.now, displayedComponents: .date)
                    }
                }
                .card()
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Toggle("Include notes", isOn: $options.includeNotes)
                    TextField("Your name (optional)", text: $options.name)
                        .textContentType(.name)
                        .padding(Theme.Spacing.sm)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                }
                .font(Theme.Typeface.callout)
                .card()
                Text(summaryLine)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.gutter)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Make report", isLoading: making, action: make)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .motion(Motion.quick, value: options.range)
        .sensoryFeedback(.selection, trigger: options.range)
        .onAppear { if options.name.isEmpty { options.name = model.profileName } }
    }

    /// One chip per period; laid out in a row, two columns or a stack, whichever fits the text size.
    private var rangeChips: some View {
        ForEach(ReportOptions.Range.allCases) { range in
            ChoiceChip(title: range.title, isSelected: options.range == range) { options.range = range }
        }
    }

    private var summaryLine: String {
        let count = ReportContent(attacks: attacks, options: options).stats.count
        return count == 1 ? "1 record in this period" : "\(count) records in this period"
    }

    private func make() {
        making = true
        if !options.name.isEmpty { model.profileName = options.name }
        let content = ReportContent(attacks: attacks, options: options)
        if let made = DoctorReport.make(content) {
            file = made
            model.madeReport = true
        } else {
            notice = Notice(title: "Couldn't make the report", message: "There wasn't room to save the PDF. Free some space on this iPhone and try again.")
        }
        making = false
    }
}
