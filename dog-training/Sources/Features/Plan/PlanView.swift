import SwiftData
import SwiftUI

/// My plan: the dog's header with the Clicker, the level card with today's goal, and the path of
/// steps. Done steps carry a tick, the current one glows, later ones wait their turn. Paid steps
/// open the plans for free users. Reaching today's goal shows "Today's goal completed!".
struct PlanView: View {
    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @State private var path = NavigationPath()
    @State private var showsClicker = false
    @State private var showsCommitment = false
    @State private var showsGoal = false
    @State private var notice: Notice?
    @State private var lockedTaps = 0

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    private var nodes: [PlanNode] { TrainingPlan.nodes(for: model.dog) }
    private var currentIndex: Int { nodes.firstIndex { !$0.isDone(in: progress) } ?? nodes.count }

    private var doneToday: Int {
        let lessons = records.filter { Calendar.current.isDateInToday($0.completedAt) }.count
        let commands = mastered.filter { Calendar.current.isDateInToday($0.masteredAt) && !model.dog.knownCommands.contains($0.commandID) }.count
        return lessons + commands
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        TabHeader {
                            PillButton(title: "Clicker", symbol: "hand.tap") { showsClicker = true }
                        }
                        LevelCard(level: currentIndex / TrainingPlan.levelSize + 1,
                                  levelProgress: Double(currentIndex % TrainingPlan.levelSize) / Double(TrainingPlan.levelSize),
                                  doneToday: doneToday, dailyGoal: model.dog.dailyGoal)
                        if !model.planTipSeen {
                            PlanTip { model.planTipSeen = true }
                                .padding(.bottom, -Theme.Spacing.xs)
                                .transition(.opacity)
                        }
                        PlanPath(nodes: nodes, progress: progress, currentIndex: currentIndex,
                                 isEntitled: model.entitled, onTap: open)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.section)
                    .animation(Motion.quick, value: model.planTipSeen)
                }
                .scrollIndicators(.hidden)
                .miniPlayerClearance()
                .statusBarScrim()
                .onAppear {
                    if currentIndex > 2, currentIndex < nodes.count {
                        reader.scrollTo(nodes[currentIndex].id, anchor: .center)
                    }
                }
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .fullScreenCover(isPresented: $showsClicker) { ClickerView() }
        .fullScreenCover(isPresented: $showsCommitment) { CommitmentView() }
        .sheet(isPresented: $showsGoal) { GoalSheet(dogName: model.dog.name, goal: model.dog.dailyGoal) }
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: lockedTaps)
        .onChange(of: doneToday) { old, new in
            if old < model.dog.dailyGoal, new >= model.dog.dailyGoal { showsGoal = true }
        }
    }

    private func open(_ index: Int) {
        let node = nodes[index]
        if !node.isFree, !model.entitled {
            lockedTaps += 1
            model.presentPaywall()
            return
        }
        if index > currentIndex {
            lockedTaps += 1
            notice = Notice(title: "Not yet", message: "Finish \(nodes[currentIndex].title) first. The plan opens one step at a time.", pose: .stay)
            return
        }
        switch node {
        case .course(let course): path.append(Route.course(course.id))
        case .command(let command): path.append(Route.command(command.id))
        case .commitment: showsCommitment = true
        }
    }
}
