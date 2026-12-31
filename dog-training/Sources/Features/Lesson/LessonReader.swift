import SwiftData
import SwiftUI

/// A lesson full screen. Biscuit walks from page to page through one place while the words change under
/// him, a checklist follows when the lesson has one, then "Was it helpful?" and "Congratulations!".
/// Finishing the last lesson of a course adds a stamp to the training passport.
struct LessonReader: View {
    let course: Course
    let lesson: Lesson

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var records: [LessonRecord]
    @State private var stage: ReaderStage = .page(0)
    @State private var forward = true
    @State private var turns = 0
    @State private var celebrations = 0
    /// The "Was it helpful?" answer on the last page; nil until one is picked.
    @State private var rating: Int?
    /// This lesson was the one that finished the course, so its stamp is new.
    @State private var finishesCourse = false
    @State private var gate = TurnGate()

    private var pageCount: Int { lesson.pages.count + (lesson.checklist == nil ? 0 : 1) }

    private var pageIndex: Int {
        switch stage {
        case .page(let index): index
        case .checklist: lesson.pages.count
        case .lessonDone, .courseDone: pageCount - 1
        }
    }

    private var isOver: Bool { stage == .lessonDone || stage == .courseDone }

    private var pose: MascotPose {
        switch stage {
        case .page(let index): lesson.pages[index].pose ?? course.pose
        case .checklist: .reading
        case .lessonDone: .celebrate
        case .courseDone: .trophy
        }
    }

    /// One step along the scene for each page.
    private var place: Double {
        let step = switch stage {
        case .page, .checklist: pageIndex
        case .lessonDone: pageCount
        case .courseDone: pageCount + 1
        }
        return course.pose.scene == .home || course.pose.scene == .park ? 0.2 + 0.16 * Double(step) : 0.5
    }

    var body: some View {
        ReaderLayout(scene: course.pose.scene, place: place, pose: pose, page: stage, forward: forward, isBig: isOver) {
            HStack {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                Spacer()
                if !isOver {
                    PageProgress(count: pageCount, current: pageIndex)
                        .transition(Drawer(edge: .top))
                }
                Spacer()
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
        } prop: {
            if stage == .courseDone { ConfettiView() }
        } words: {
            words
        } foot: {
            foot
        }
        .sensoryFeedback(.selection, trigger: turns)
        .sensoryFeedback(.success, trigger: celebrations)
    }

    @ViewBuilder private var words: some View {
        switch stage {
        case .page(let index):
            let page = lesson.pages[index]
            ReaderWords(kicker: index == 0 ? lesson.title : nil, title: page.title, text: page.text, tip: page.tip) {
                if index == lesson.pages.count - 1 && lesson.checklist == nil {
                    HelpfulPicker(rating: $rating)
                }
            }
        case .checklist:
            ChecklistPage(lesson: lesson) { HelpfulPicker(rating: $rating) }
        case .lessonDone:
            ReaderWords(title: "Congratulations!", text: "You've completed the lesson. One more step toward a well-trained dog.", centered: true) { EmptyView() }
        case .courseDone:
            ReaderWords(title: "Course complete!", text: courseDoneText, centered: true) { EmptyView() }
        }
    }

    /// The first course is finished before the passport exists.
    private var courseDoneText: String {
        "You've finished \"\(course.title)\". " + (model.passportIssued == nil
            ? "Its stamp comes with the training passport, after the pledges."
            : "A new stamp is in the training passport.")
    }

    private var foot: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if canGoBack {
                BackDisc(label: "Previous page", action: back)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
            PrimaryButton(title: buttonTitle, action: next)
        }
    }

    private var canGoBack: Bool { pageIndex > 0 && !isOver }

    private var buttonTitle: String {
        switch stage {
        case .page: pageIndex == pageCount - 1 ? "Complete" : "Next"
        case .checklist: "Complete"
        case .lessonDone: finishesCourse ? "Continue" : "Done"
        case .courseDone: "Done"
        }
    }

    private func next() {
        guard gate.opens() else { return }
        switch stage {
        case .page(let index):
            if index < lesson.pages.count - 1 { go(.page(index + 1)) } else if lesson.checklist != nil { go(.checklist) } else { complete() }
        case .checklist: complete()
        case .lessonDone: if finishesCourse { go(.courseDone) } else { dismiss() }
        case .courseDone: dismiss()
        }
    }

    private func back() {
        guard canGoBack else { return }
        forward = false
        turns += 1
        withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { stage = .page(pageIndex - 1) }
    }

    private func go(_ next: ReaderStage) {
        forward = true
        turns += 1
        withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { stage = next }
    }

    private func complete() {
        if let existing = records.first(where: { $0.lessonID == lesson.id }) {
            existing.rating = rating ?? existing.rating
        } else {
            context.insert(LessonRecord(lessonID: lesson.id, rating: rating))
            let done = Set(records.map(\.lessonID)).union([lesson.id])
            finishesCourse = course.lessons.allSatisfy { done.contains($0.id) }
        }
        try? context.save()
        celebrations += 1
        go(.lessonDone)
    }
}
