import SwiftData
import SwiftUI

/// Two questions, then a journal made for the answers. The answers also set the ruling new
/// journals start with.
struct SurveySheet: View {
    let onFinish: (Journal) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0
    @State private var picks: [String: String] = [:]
    @State private var made: Journal?

    private var question: SurveyQuestion? {
        SurveyConfig.questions.indices.contains(step) ? SurveyConfig.questions[step] : nil
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: made == nil ? "Suggestion" : nil) { dismiss() }
            SurveyProgress(step: step, count: SurveyConfig.questions.count)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .opacity(made == nil ? 1 : 0)
                .accessibilityHidden(made != nil)
            ZStack {
                if let question {
                    questionView(question)
                        .id(question.id)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                } else if let made {
                    result(made)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .animation(Motion.step, value: step)
            bottomButton
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.background)
        .presentationDetents([.large])
        .sensoryFeedback(.selection, trigger: picks)
        .sensoryFeedback(.success, trigger: made?.id)
    }

    private func questionView(_ question: SurveyQuestion) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(question.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Pick the one that fits best.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(question.options) { option in
                    OptionRow(option: option, isSelected: picks[question.id] == option.id) {
                        picks[question.id] = option.id
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
    }

    private func result(_ journal: Journal) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            JournalCover(coverID: journal.coverID, band: journal.band, width: 170)
                .padding(.top, Theme.Spacing.section)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Your journal is ready")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("\(journal.title) is on your shelf with \(journal.template.title.lowercased()) pages. New journals start the same way; you can change it any time.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    @ViewBuilder
    private var bottomButton: some View {
        if let made {
            PrimaryButton(title: "Open my shelf") { onFinish(made) }
        } else if let question {
            PrimaryButton(title: step == SurveyConfig.questions.count - 1 ? "Make my journal" : "Next", isEnabled: picks[question.id] != nil) {
                if step == SurveyConfig.questions.count - 1 {
                    finish()
                } else {
                    step += 1
                }
            }
        }
    }

    private func finish() {
        let use = picks[SurveyConfig.useQuestion.id]
        let feature = picks[SurveyConfig.featureQuestion.id]
        model.answers = picks
        model.defaultTemplate = SurveyConfig.template(feature: feature)
        model.surveyDone = true
        let journal = JournalStore.makeJournal(
            title: SurveyConfig.journalTitle(use: use, feature: feature),
            coverID: SurveyConfig.cover(feature: feature),
            band: 0xE8A030,
            template: model.defaultTemplate,
            in: context
        )
        try? context.save()
        step += 1
        made = journal
    }
}
