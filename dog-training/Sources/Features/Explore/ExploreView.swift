import SwiftData
import SwiftUI

/// Explore: the library in rails (Troubleshooting, Commands, Programs, Games), each with View all,
/// a Live walking card and the Clicker at the top.
struct ExploreView: View {
    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @State private var showsClicker = false

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    TabHeader {
                        PillButton(title: "Clicker", symbol: "hand.tap") { showsClicker = true }
                    }
                    rail(.troubleshooting)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        RailHeader(title: "Commands", route: .commands)
                        ScrollView(.horizontal) {
                            HStack(spacing: Theme.Spacing.sm) {
                                ForEach(Library.commands) { command in
                                    NavigationLink(value: Route.command(command.id)) {
                                        CommandCard(command: command, isMastered: progress.commands.contains(command.id))
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                        .scrollClipDisabled()
                    }
                    rail(.program)
                    LiveWalkCard { model.tab = .walks }
                    rail(.game)
                    rail(.basics)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .miniPlayerClearance()
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .fullScreenCover(isPresented: $showsClicker) { ClickerView() }
    }

    private func rail(_ kind: CourseKind) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            RailHeader(title: kind.title, route: .catalog(kind))
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(Library.courses.filter { $0.kind == kind }) { course in
                        NavigationLink(value: Route.course(course.id)) {
                            CourseCard(course: course, done: progress.lessonsDone(in: course),
                                       isLocked: !course.isFree && !model.entitled)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }
}
