import SwiftData
import SwiftUI

/// A test's page: art, tags, description, what you get, and Get started or Continue. Locked tests
/// offer the trial instead; finished ones show the last result.
struct TestDetailView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \TestRecord.startedAt, order: .reverse) private var allRecords: [TestRecord]
    let test: TestDefinition
    @State private var running: TestRecord?
    @State private var showsResult: TestRecord?
    @State private var expanded = false

    var body: some View {
        let records = allRecords.filter { $0.testID == test.id }
        let inProgress = records.first { !$0.isComplete }
        let lastResult = records.first(where: \.isComplete)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Image(test.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(test.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    FlowLayout(spacing: Theme.Spacing.xs) {
                        TagPill(text: "\(test.minutes) min", symbol: "clock")
                        TagPill(text: "\(test.questions.count) questions", symbol: "list.bullet")
                        ForEach(test.tags, id: \.self) { TagPill(text: $0) }
                    }
                    Text(test.about)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(expanded ? nil : 3)
                    Button(expanded ? "Show less" : "Show full description") { expanded.toggle() }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("What you get")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    ForEach(Array(test.benefits.enumerated()), id: \.offset) { offset, benefit in
                        Label(benefit, systemImage: ["sparkles", "heart.text.square", "lightbulb"][offset % 3])
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
                if let lastResult, let outcome = lastResult.outcomeID.flatMap({ id in test.outcomes.first { $0.id == id } }) {
                    Button { showsResult = lastResult } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Your last result")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                                Text(outcome.headline)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Theme.secondary)
                        }
                        .card(fill: Theme.Tint.sun)
                    }
                    .buttonStyle(PressStyle())
                }
                Text(TestCatalog.disclaimer)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(Theme.Spacing.gutter)
        }
        .paperBackground()
        .safeAreaInset(edge: .bottom) {
            startButton(inProgress: inProgress, hasResult: lastResult != nil)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.paper.opacity(0.95))
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: "Try the \(test.title) \(test.kind == .quiz ? "quiz" : "test") on \(AppConfig.name).") {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share test")
            }
        }
        .fullScreenCover(item: $running) { record in
            TestRunnerView(test: test, record: record).toastHost()
        }
        .sheet(item: $showsResult) { record in
            NavigationStack {
                TestResultView(test: test, record: record) { showsResult = nil }
            }
        }
    }

    @ViewBuilder
    private func startButton(inProgress: TestRecord?, hasResult: Bool) -> some View {
        if !model.canTake(test) {
            PrimaryButton(title: "Unlock with free trial") { model.presentsPaywall = true }
        } else if let inProgress, inProgress.answeredCount > 0 {
            PrimaryButton(title: "Continue to question \(inProgress.resumeIndex + 1)") { running = inProgress }
        } else {
            PrimaryButton(title: hasResult ? "Retake" : "Get started") {
                if let inProgress {
                    running = inProgress
                } else {
                    let record = TestRecord(testID: test.id, questionCount: test.questions.count)
                    context.insert(record)
                    running = record
                }
            }
        }
    }
}
