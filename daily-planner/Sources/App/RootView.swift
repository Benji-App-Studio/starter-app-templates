import SwiftUI

/// Picks the one page the app shows: first run, then the plans until closed or bought, then the
/// app. Pages never navigate to each other; they change `AppModel`. Between two of them a large bed
/// sheet is pulled across on its rope.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The page on the screen. It changes while the sheet covers it.
    @State private var shown: AppModel.Stage?
    /// -1 waits at the right, 0 covers the screen, 1 is gone to the left.
    @State private var linen: CGFloat = -1
    @State private var fade = 1.0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            page(shown ?? model.stage)
                .opacity(fade)
            if linen > -1 { LinenSheet(place: linen) }
        }
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .onChange(of: model.stage) { old, new in
            if shown == nil { shown = old }
            Task { await change(to: new) }
        }
        .background(AlertScheduler())
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(model.tint)
    }

    @ViewBuilder
    private func page(_ stage: AppModel.Stage) -> some View {
        switch stage {
        case .onboarding: FirstRunView()
        case .paywall: PaywallFlow()
        case .app: MainView()
        }
    }

    private func change(to stage: AppModel.Stage) async {
        if reduceMotion {
            withAnimation(Motion.still) { fade = 0 }
            try? await Task.sleep(for: .milliseconds(200))
            shown = model.stage
            withAnimation(Motion.still) { fade = 1 }
            return
        }
        linen = -0.999
        withAnimation(Motion.linen) { linen = 0 }
        try? await Task.sleep(for: .milliseconds(800))
        shown = model.stage
        try? await Task.sleep(for: .milliseconds(180))
        withAnimation(Motion.linen) { linen = 1 }
        try? await Task.sleep(for: .milliseconds(800))
        linen = -1
    }
}
