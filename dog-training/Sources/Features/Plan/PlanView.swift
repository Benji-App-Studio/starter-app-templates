import SwiftData
import SwiftUI

/// My plan: the dog's header with the Clicker, the level card with today's goal, and the path of
/// steps, with Biscuit on the next one. Paid steps open the plans for free users. Reaching today's goal
/// shows "Today's goal completed!" once he has walked on.
struct PlanView: View {
    @Environment(AppModel.self) private var model
    @Query private var records: [LessonRecord]
    @Query private var mastered: [MasteredCommand]
    @State private var path = NavigationPath()
    @State private var showsClicker = false
    @State private var showsCommitment = false
    @State private var showsGoal = false
    /// Today's goal was reached under a lesson or a trainer; the sheet waits until they are closed.
    @State private var owesGoal = false
    @State private var notice: Notice?
    @State private var lockedTaps = 0
    @State private var hasFoundPlace = false

    private var progress: TrainingProgress {
        TrainingProgress(records: records, mastered: mastered, pledged: model.passportIssued != nil)
    }

    private var isVisible: Bool {
        model.tab == .plan && model.pushedPages == 0 && path.isEmpty && !showsClicker && !showsCommitment && !model.showsProfile
            && model.presentedPaywall == nil
    }

    private var nodes: [PlanNode] { TrainingPlan.nodes(for: model.dog) }
    private var currentIndex: Int { nodes.firstIndex { !$0.isDone(in: progress) } ?? nodes.count }

    /// The level Biscuit stands in, as marked on the trail; the last one stays, full, when the plan is done.
    private var level: Int { min(currentIndex, nodes.count - 1) / TrainingPlan.levelSize + 1 }
    private var levelProgress: Double {
        currentIndex == nodes.count ? 1 : Double(currentIndex % TrainingPlan.levelSize) / Double(TrainingPlan.levelSize)
    }

    /// Lessons, new commands and the pledges all count toward today's goal.
    private var doneToday: Int {
        let lessons = records.filter { Calendar.current.isDateInToday($0.completedAt) }.count
        let commands = mastered.filter { Calendar.current.isDateInToday($0.masteredAt) && !model.dog.knownCommands.contains($0.commandID) }.count
        let pledges = model.passportIssued.map { Calendar.current.isDateInToday($0) ? 1 : 0 } ?? 0
        return lessons + commands + pledges
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { reader in
                ScrollView {
                    // Room for Biscuit's head over the first stop.
                    VStack(spacing: Theme.Spacing.section) {
                        TabHeader {
                            PillButton(title: "Clicker", symbol: "hand.tap") { showsClicker = true }
                        }
                        LevelCard(level: level, levelProgress: levelProgress,
                                  doneToday: doneToday, dailyGoal: model.dog.dailyGoal)
                        if !model.planTipSeen {
                            PlanTip { model.planTipSeen = true }
                                .transition(Unfold())
                        }
                        PlanPath(nodes: nodes, progress: progress, currentIndex: currentIndex,
                                 isEntitled: model.entitled, isVisible: isVisible, onTap: open) { next in
                            withAnimation(Motion.trail) { reader.scrollTo(nodes[next].id, anchor: .center) }
                        } onArrived: {
                            if owesGoal {
                                owesGoal = false
                                showsGoal = true
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.section)
                    .motion(Motion.unfold, value: model.planTipSeen)
                }
                .scrollIndicators(.hidden)
                .tabPage()
                .statusBarScrim()
                .onAppear {
                    // Once: coming back from a page, Biscuit sets off from where he stands.
                    guard !hasFoundPlace else { return }
                    hasFoundPlace = true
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
            if old < model.dog.dailyGoal, new >= model.dog.dailyGoal { owesGoal = true }
        }
    }

    private func open(_ index: Int) {
        let node = nodes[index]
        if !node.isFree, !model.entitled, !node.isDone(in: progress) {
            lockedTaps += 1
            model.presentPaywall()
            return
        }
        if index > currentIndex, !node.isDone(in: progress) {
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
