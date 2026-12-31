import SwiftUI

/// Starts a class from a page with Noa's room. The page leaves, the room stays, and the class opens in
/// the same room. A locked class opens the paywall, and before the first class there are a few tips.
@Observable
final class ClassStart {
    /// True from the moment the page leaves until it is back.
    private(set) var isLeaving: Bool
    var launch: ClassLaunch?
    var showsTips = false
    /// Set when the class is locked: what the paywall is about.
    var locked: PaywallTopic?
    /// Set by the page: where its wall meets its floor.
    @ObservationIgnored var horizon: CGFloat?
    @ObservationIgnored private var waiting: ClassLaunch?

    /// `isAway` when the page has to come in over a room that is already on the screen.
    init(isAway: Bool = false) {
        isLeaving = isAway
    }

    func start(_ item: StretchClass, program: StretchProgram? = nil, day: Int? = nil, model: AppModel) {
        guard !isLeaving else { return }
        guard program.map(model.isUnlocked) ?? model.isUnlocked(item) else {
            return locked = program.map(PaywallTopic.program) ?? .stretchClass(item)
        }
        let launch = ClassLaunch(stretchClass: item, programID: program?.id, programDay: day)
        if model.showsClassTips {
            waiting = launch
            showsTips = true
        } else {
            leave(for: launch)
        }
    }

    /// The tips were read, so the class may start when their sheet is gone.
    func acceptTips(model: AppModel) {
        model.showsClassTips = false
        showsTips = false
    }

    func tipsClosed(model: AppModel) {
        defer { waiting = nil }
        guard let waiting, !model.showsClassTips else { return }
        leave(for: waiting)
    }

    private func leave(for launch: ClassLaunch) {
        withAnimation(Motion.leave) { isLeaving = true }
        Task {
            try? await Task.sleep(for: Motion.leaving)
            var launch = launch
            launch.horizon = horizon
            // The class opens in the room that is already there, so nothing slides in.
            withTransaction(\.disablesAnimations, true) { self.launch = launch }
        }
    }

    func comeBack() {
        withAnimation(Motion.arrive) { isLeaving = false }
    }
}

extension View {
    /// Presents what belongs to the start of a class: tips, paywall and the class itself.
    func presentsClass(_ start: ClassStart) -> some View {
        modifier(ClassPresenter(start: start))
    }
}

private struct ClassPresenter: ViewModifier {
    @Bindable var start: ClassStart
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $start.showsTips, onDismiss: { start.tipsClosed(model: model) }) {
                ClassTipsSheet { start.acceptTips(model: model) }
            }
            .sheet(item: $start.locked) { topic in
                PaywallView(topic: topic) { start.locked = nil }
            }
            .fullScreenCover(item: $start.launch, onDismiss: { start.comeBack() }) { launch in
                PlayerView(launch: launch)
            }
            .onChange(of: model.entitled) { _, entitled in
                if entitled { start.locked = nil }
            }
    }
}
