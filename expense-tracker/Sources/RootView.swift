import SwiftData
import SwiftUI

/// Picks the one page the app shows: the first run, then the price page once, then the app. The price
/// page is soft: closing it opens the app, and locked things raise it again through
/// `AppModel.paywallRequest`. Pages never open each other; they change `AppModel`.
///
/// Between two of them the page goes down into a big envelope and the next one comes out of it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @State private var shown: AppModel.Stage
    /// 0: the envelope is below the screen. 1: it covers the page.
    @State private var cover = 0.0
    @State private var isTurning = false

    init(stage: AppModel.Stage) {
        _shown = State(initialValue: stage)
    }

    var body: some View {
        @Bindable var model = model
        ZStack {
            PaperBackground()
            Group {
                switch shown {
                case .onboarding: OnboardingView()
                case .paywall: PaywallView(feature: .everything, isFirstRun: true) { model.paywallSeen = true }
                case .app: MainView()
                }
            }
            .transition(.identity)
            .modifier(IntoEnvelope(cover: cover, fades: reduceMotion))
            if isTurning {
                BigPocket(cover: cover).transition(.identity)
            }
        }
        .allowsHitTesting(!isTurning)
        .onChange(of: model.stage) { turn() }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refresh() }
        .sheet(item: $model.paywallRequest) { feature in
            PaywallView(feature: feature) { model.paywallRequest = nil }
        }
        .sensoryFeedback(trigger: model.entitled) { old, new in
            !old && new && model.haptics ? .success : nil
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }

    private func turn() {
        guard !reduceMotion else {
            withAnimation(Motion.fade) { cover = 1 } completion: {
                shown = model.stage
                withAnimation(Motion.fade) { cover = 0 }
            }
            return
        }
        isTurning = true
        Task {
            // The envelope lies below the screen for one frame first, or it would appear instead of rise.
            try? await Task.sleep(for: .milliseconds(30))
            withAnimation(.timingCurve(0.4, 0, 0.7, 0.85, duration: 0.45)) { cover = 1 } completion: {
                shown = model.stage
                Task {
                    // The new page is built behind the envelope before it goes down.
                    try? await Task.sleep(for: .milliseconds(60))
                    withAnimation(.timingCurve(0.25, 0.15, 0.25, 1, duration: 0.65)) { cover = 0 } completion: { isTurning = false }
                }
            }
        }
    }

    private func refresh() {
        LedgerStore.seedIfNeeded(context)
        model.renewToday()
    }
}

/// The page sinks a little and gets smaller, as a letter does on its way into an envelope. With Reduce
/// Motion it only fades.
private struct IntoEnvelope: ViewModifier, Animatable {
    var cover: Double
    let fades: Bool
    var animatableData: Double {
        get { cover }
        set { cover = newValue }
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(fades ? 1 : 1 - 0.12 * cover, anchor: .bottom)
            .offset(y: fades ? 0 : 90 * cover)
            .compositingGroup()
            .opacity(fades ? 1 - cover : 1)
    }
}

/// The front of an envelope as wide as the screen. It comes up over the page, V first.
private struct BigPocket: View, Animatable {
    var cover: Double
    var animatableData: Double {
        get { cover }
        set { cover = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width * 1.12
            let height = proxy.size.height * 1.45
            PocketShape(depth: 0.16, corner: 0)
                .fill(Theme.envelope(Theme.accent))
                .overlay { WashTexture(tint: Theme.accent, strength: 0.42).clipShape(PocketShape(depth: 0.16, corner: 0)) }
                .overlay { PocketShape(depth: 0.16, corner: 0).stroke(Theme.accent.opacity(0.5), lineWidth: 1) }
                .shadow(color: Theme.shadow, radius: 18, y: -4)
                .frame(width: width, height: height)
                .offset(x: -proxy.size.width * 0.06, y: proxy.size.height * 1.04 - cover * proxy.size.height * 1.3)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
