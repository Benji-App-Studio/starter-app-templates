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
    /// The open record "Get started" would clear, while its confirm card is up.
    @State private var restarting: TestRecord?

    var body: some View {
        let records = allRecords.filter { $0.testID == test.id }
        let inProgress = records.first { !$0.isComplete }
        let lastResult = records.first(where: \.isComplete)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Image(test.cover)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.detailArt)
                        .clipShape(.rect(cornerRadius: Theme.Radius.control - 2))
                        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control - 2).strokeBorder(.white.opacity(0.8), lineWidth: 2))
                        .shadow(color: Theme.shadow, radius: 10, y: 4)
                        .padding(.top, -Theme.Size.detailArt / 2)
                        .padding(.bottom, Theme.Spacing.xs)
                        .accessibilityHidden(true)
                    Text(test.title)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.xxs + 2) {
                        TagPill(text: "\(test.minutes) min")
                        TagPill(text: "\(test.questions.count) questions")
                    }
                    Text(test.about)
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.ink.opacity(0.85))
                        .lineLimit(expanded ? nil : 3)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { expanded.toggle() } label: {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Text(expanded ? "Show less" : "Show full description")
                            Image(systemName: "chevron.down")
                                .font(.system(.caption, weight: .bold))
                                .rotationEffect(.degrees(expanded ? 180 : 0))
                        }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
                .padding(.top, Theme.Size.detailArt / 2)
                .animation(Motion.quick, value: expanded)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("What you get")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                    ForEach(Array(test.benefits.enumerated()), id: \.offset) { offset, benefit in
                        HStack(spacing: Theme.Spacing.sm) {
                            ZStack {
                                Image(systemName: "seal.fill")
                                    .font(.system(size: 34))
                                    .foregroundStyle(Theme.Tint.skyInk.opacity(0.8))
                                Image(systemName: ["list.bullet", "square.grid.2x2.fill", "lightbulb.fill"][offset % 3])
                                    .font(.system(.caption, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                            .frame(width: Theme.Size.smallIcon + 4)
                            .accessibilityHidden(true)
                            Text(benefit)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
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
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // The page fades into paper behind the button, so rows never show through it.
            VStack(spacing: 0) {
                LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper], startPoint: .top, endPoint: .bottom)
                    .frame(height: Theme.Spacing.lg)
                    .allowsHitTesting(false)
                startButton(inProgress: inProgress, hasResult: lastResult != nil)
                    .padding(.horizontal, Theme.Size.onboardingButtonInset)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(Theme.paper)
            }
        }
        .toolbarVisibility(.hidden, for: .tabBar)
        .centeredDialog(isPresented: Binding(get: { restarting != nil }, set: { if !$0 { restarting = nil } }),
                        title: "Start over?",
                        message: "Your answers so far will be cleared.",
                        actions: [DialogAction(title: "Cancel", role: .cancel),
                                  DialogAction(title: "Start over", role: .destructive) { restart() }])
        .navigationTitle(test.title)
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
            PrimaryButton(title: "Unlock with free trial", halo: true) { model.presentsPaywall = true }
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                if let inProgress, inProgress.answeredCount > 0 {
                    Button { running = inProgress } label: {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Text("Continue to question \(inProgress.resumeIndex + 1)/\(test.questions.count)")
                                .monospacedDigit()
                            Image(systemName: "chevron.right")
                                .font(.system(.caption, weight: .bold))
                        }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control - 2))
                        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control - 2).strokeBorder(Theme.accent, lineWidth: 2))
                    }
                    .buttonStyle(PressStyle())
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                PrimaryButton(title: hasResult ? "Retake" : "Get started", halo: true) {
                    if let inProgress, inProgress.answeredCount > 0 {
                        restarting = inProgress
                    } else if let inProgress {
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

    /// Starting over reuses the open record with its answers cleared.
    /// The runner opens once the confirm card has left, so the two covers never overlap.
    private func restart() {
        guard let record = restarting else { return }
        record.answers = Array(repeating: -1, count: test.questions.count)
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            running = record
        }
    }
}
