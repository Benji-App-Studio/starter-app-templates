import SwiftData
import SwiftUI

/// A lesson full screen: pages that slide sideways with a progress row on top, a checklist when the
/// lesson has one, "Was it helpful?" at the end of the last page, then "Congratulations!".
/// Finishing the last lesson of a course adds a stamp to the training passport.
struct LessonReader: View {
    let course: Course
    let lesson: Lesson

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

    private var pageCount: Int { lesson.pages.count + (lesson.checklist == nil ? 0 : 1) }

    private var pageIndex: Int {
        switch stage {
        case .page(let index): index
        case .checklist: lesson.pages.count
        default: pageCount - 1
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() }
                PageProgress(count: pageCount, current: pageIndex)
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            ZStack {
                content
                    .id(stage)
                    .transition(Motion.pageTransition(forward: forward, reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity)
            .clipped()
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: stage)
        .sensoryFeedback(.selection, trigger: turns)
        .sensoryFeedback(.success, trigger: celebrations)
    }

    @ViewBuilder private var content: some View {
        switch stage {
        case .page(let index):
            PageView(page: lesson.pages[index], fill: course.kind.fill) {
                if index == lesson.pages.count - 1 && lesson.checklist == nil {
                    HelpfulPicker(rating: $rating)
                }
            }
            .safeAreaInset(edge: .bottom) { pageButtons(index: index) }
        case .checklist:
            ChecklistPage(lesson: lesson) {
                HelpfulPicker(rating: $rating)
            }
            .safeAreaInset(edge: .bottom) {
                bottomBar { PrimaryButton(title: "Complete") { complete() } }
            }
        case .lessonDone:
            CelebrationPage(pose: .celebrate, title: "Congratulations!",
                            message: "You've completed the lesson. Another step closer to your fluffy friend.",
                            button: isCourseDone ? "Continue" : "Done") {
                if isCourseDone { go(.courseDone) } else { dismiss() }
            }
        case .courseDone:
            CelebrationPage(pose: .trophy, title: "Course complete!",
                            message: "You've finished \"\(course.title)\". A new stamp is in the training passport.",
                            button: "Done", showsConfetti: true) { dismiss() }
        }
    }

    private var isCourseDone: Bool {
        let done = Set(records.map(\.lessonID))
        return course.lessons.allSatisfy { done.contains($0.id) }
    }

    private func pageButtons(index: Int) -> some View {
        bottomBar {
            HStack(spacing: Theme.Spacing.sm) {
                if index > 0 {
                    Button { back(from: index) } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                            .background(Theme.surface, in: .circle)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Previous page")
                }
                let last = index == lesson.pages.count - 1
                PrimaryButton(title: last && lesson.checklist == nil ? "Complete" : "Next") {
                    if !last { go(.page(index + 1)) } else if lesson.checklist != nil { go(.checklist) } else { complete() }
                }
            }
        }
    }

    private func bottomBar<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func go(_ next: ReaderStage) {
        forward = true
        turns += 1
        stage = next
    }

    private func back(from index: Int) {
        forward = false
        turns += 1
        stage = .page(index - 1)
    }

    private func complete() {
        if let existing = records.first(where: { $0.lessonID == lesson.id }) {
            existing.rating = rating ?? existing.rating
        } else {
            context.insert(LessonRecord(lessonID: lesson.id, rating: rating))
        }
        try? context.save()
        celebrations += 1
        go(.lessonDone)
    }
}
