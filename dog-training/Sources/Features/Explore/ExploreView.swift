import SwiftData
import SwiftUI

/// Explore: a search over everything, then the library in rails (Troubleshooting, Commands, Programs,
/// Games), each with View all, and a Live walking card. The Clicker is at the top.
struct ExploreView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @State private var showsClicker = false
    @State private var query = ""
    @State private var isSearching = false
    @FocusState private var focused: Bool

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TabHeader {
                        PillButton(title: "Clicker", symbol: "hand.tap") { showsClicker = true }
                    }
                    SearchField(text: $query, isActive: isSearching, isFocused: $focused, onCancel: cancel)
                    ZStack(alignment: .top) {
                        if isSearching {
                            SearchResults(query: query, progress: progress, isEntitled: model.entitled) { query = $0 }
                                .transition(WordSwap())
                        } else {
                            rails
                                .transition(WordSwap())
                        }
                    }
                    .padding(.top, Theme.Spacing.xxs)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .tabPage()
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .onChange(of: focused) { _, isOn in
            if isOn { withAnimation(Motion.reduced(Motion.unfold, reduceMotion: reduceMotion)) { isSearching = true } }
        }
        .fullScreenCover(isPresented: $showsClicker) { ClickerView() }
    }

    private var rails: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            rail(.troubleshooting)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                RailHeader(title: "Commands", route: .commands)
                row {
                    ForEach(Library.commands) { command in
                        NavigationLink(value: Route.command(command.id)) {
                            CommandCard(command: command, isMastered: progress.commands.contains(command.id))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            rail(.program)
            LiveWalkCard { model.tab = .walks }
            rail(.game)
            rail(.basics)
        }
    }

    private func rail(_ kind: CourseKind) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            RailHeader(title: kind.title, route: .catalog(kind))
            row {
                ForEach(Library.courses.filter { $0.kind == kind }) { course in
                    NavigationLink(value: Route.course(course.id)) {
                        CourseCard(course: course, done: progress.lessonsDone(in: course),
                                   isLocked: !course.isFree && !model.entitled)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }

    private func row(@ViewBuilder _ cards: () -> some View) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: Theme.Spacing.sm) { cards() }
                .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned(limitBehavior: .never))
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private func cancel() {
        focused = false
        withAnimation(Motion.reduced(Motion.unfold, reduceMotion: reduceMotion)) {
            isSearching = false
            query = ""
        }
    }
}
