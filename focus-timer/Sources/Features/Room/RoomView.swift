import SwiftUI

/// The one screen of the app: the pet's room under the sky. Everything else is a cream card over
/// the dimmed room, or the full-screen shop. The bottom of the screen follows the timer: the home
/// bar, the timer device, the countdown, the break question or decorate mode.
struct RoomView: View {
    @Environment(RoomStore.self) private var room
    @Environment(FocusTimer.self) private var timer
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mode: RoomMode = .home
    @State private var card: RoomCard?
    @State private var showsShop = false
    @State private var toast: String?
    @State private var idlePose: Pose = .idle
    /// The Pro card during a break shows once per launch, never every break.
    @State private var upsellShown = false
    /// One haptic per furniture outcome: a purchase, or owned furniture moved in or out.
    @State private var bought = 0
    @State private var moved = 0

    var body: some View {
        ZStack {
            scene
                .ignoresSafeArea(.keyboard)
            cardLayer
        }
        .overlay(alignment: .top) {
            if let toast {
                Toast(text: toast)
                    .padding(.top, Theme.Size.toastTop)
                    .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                    .task(id: toast) {
                        try? await Task.sleep(for: Motion.toastStay)
                        self.toast = nil
                    }
            }
        }
        .animation(Motion.step, value: mode)
        .animation(Motion.step, value: timer.state.kind)
        .animation(Motion.card, value: card)
        .animation(Motion.card, value: toast)
        .fullScreenCover(isPresented: $showsShop) {
            ShopView()
        }
        .sensoryFeedback(trigger: timer.state.kind, timerFeedback)
        .sensoryFeedback(.success, trigger: bought)
        .sensoryFeedback(.impact(weight: .light), trigger: moved)
        .sensoryFeedback(.warning, trigger: card) { _, new in
            if case .notEnough = new { true } else { false }
        }
        .onChange(of: timer.state.kind, initial: true) { _, kind in
            if kind == .finished || kind == .failed { card = .result }
            if kind == .finished { SoundEffects.play(.done, enabled: room.state.sounds) }
            if kind == .failed { SoundEffects.play(.burnt, enabled: room.state.sounds) }
            if kind == .resting, !model.entitled, !upsellShown {
                upsellShown = true
                card = .upsell
            }
        }
        .onAppear { idlePose = [.idle, .mug, .water].randomElement() ?? .idle }
    }

    /// The sky, the top bar, the room and the bottom area. It ignores the keyboard so the room
    /// never squeezes while a card's field is focused.
    private var scene: some View {
        VStack(spacing: Theme.Spacing.sm) {
            RoomTopBar(onCookies: openShop, onPies: { show(.paywall) })
                .modifier(Dimmed(on: isDimmed))
                .opacity(settingsUp ? 0 : 1)
            SpeechBubble(text: bubble, plain: isFocusing)
                .padding(.horizontal, Theme.Spacing.gutter)
                .modifier(Dimmed(on: isDimmed && !isFocusing))
                // A toast takes the bubble's place for its moment; the two never stack.
                .opacity(toast == nil && !settingsUp ? 1 : 0)
                .animation(Motion.card, value: toast)
                .accessibilityHidden(toast != nil)
            RoomArt(
                items: RoomSlot.allCases.compactMap(room.item(in:)),
                pet: isFocusing ? nil : (room.skin, pose),
                showsMarkers: mode == .decorate && timer.state.session == nil,
                onMarker: { show(.pickItem($0)) }
            )
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(maxHeight: .infinity)
            .modifier(Dimmed(on: isDimmed))
            .overlay {
                // While the oven is on the pet steps out of the dimmed room, big and bright.
                if isFocusing {
                    PetView(skin: room.skin, pose: pose, size: Theme.Size.focusPet)
                        .transition(Motion.popTransition(from: Motion.placeFrom, reduceMotion: reduceMotion))
                        .accessibilityHidden(true)
                }
            }
            .overlay(alignment: .bottom) {
                if case .setup(let phase) = mode, timer.state.session == nil {
                    TimerSetupPanel(phase: phase, onLocked: { show(.proRequired) })
                        .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                }
            }
            .animation(Motion.step, value: room.state.placed)
            bottom
                .opacity(settingsUp ? 0 : 1)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(minHeight: Theme.Size.bottomArea, alignment: .bottom)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.xs)
        .accessibilityHidden(card != nil)
        .background {
            ZStack {
                SkyBackground()
                if isDimmed {
                    Theme.focusTint.ignoresSafeArea().transition(.opacity)
                }
            }
            .animation(Motion.tint, value: isDimmed)
        }
    }

    // MARK: Bottom

    @ViewBuilder
    private var bottom: some View {
        if let session = timer.state.session {
            if session.phase == .focus {
                RunningBar(session: session, onCancel: { timer.cancel() }, onStop: { show(.stopConfirm) })
            } else {
                HStack(alignment: .bottom) {
                    ArtButton(art: "icon-shop", size: Theme.Size.stackIcon, label: "Shop", action: openShop)
                    RunningBar(session: session, onCancel: {}, onStop: timer.stop)
                    ArtButton(art: "icon-settings", size: Theme.Size.stackIcon, label: "Settings") { show(.settings) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
        } else {
            switch mode {
            case .home:
                RoomHomeBar(
                    onShop: openShop,
                    onFocus: { mode = .setup(.focus) },
                    onDecorate: { mode = .decorate },
                    onPet: { show(.editPet) },
                    onSettings: { show(.settings) }
                )
            case .setup(let phase):
                SetupButtons(
                    onStart: { start(phase, minutes: phase == .focus ? room.state.focusMinutes : room.state.breakMinutes) },
                    onBack: { mode = .home }
                )
            case .breakPrompt:
                BreakPromptBar(onYes: { mode = .setup(.rest) }, onNo: { mode = .home })
            case .decorate:
                HStack(alignment: .bottom) {
                    ArtButton(art: "icon-shop", size: Theme.Size.stackIcon, label: "Shop", action: openShop)
                    Spacer(minLength: Theme.Spacing.xs)
                    Button("DONE\nDECORATING") { mode = .home }
                        .buttonStyle(.compact(minWidth: Theme.Size.pairButton))
                        .accessibilityLabel("Done decorating")
                    Spacer(minLength: Theme.Spacing.xs)
                    ArtButton(art: "icon-settings", size: Theme.Size.stackIcon, label: "Settings") { show(.settings) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
        }
    }

    // MARK: Cards

    @ViewBuilder
    private var cardLayer: some View {
        if let card {
            ZStack {
                Theme.scrim
                    .ignoresSafeArea()
                    .onTapGesture { if dismissable(card) { close() } }
                    .accessibilityHidden(true)
                cardView(card)
                    .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                    .accessibilityAddTraits(.isModal)
            }
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func cardView(_ card: RoomCard) -> some View {
        switch card {
        case .stopConfirm:
            StopConfirmCard(name: room.petName, onKeep: close, onStop: { timer.stop(); close() })
        case .result:
            ResultCard(state: timer.state, onDone: finishResult)
        case .pickItem(let slot):
            PickItemCard(slot: slot, onChoose: choose, onClear: { room.clear(slot); moved += 1; close() }, onCancel: close)
        case .purchase(let id):
            if let item = Catalog.item(id) {
                PurchaseCard(item: item, onBuy: { buy(item) }, onCancel: { show(.pickItem(item.slot)) })
            }
        case .notEnough(let id):
            if let item = Catalog.item(id) {
                NotEnoughCard(item: item, onFocus: { close(); mode = .setup(.focus) }, onPro: { show(.paywall) }, onClose: close)
            }
        case .editPet:
            EditPetCard(onShop: { close(); openShop() }, onClose: close)
        case .paywall:
            PaywallCard(onClose: close)
        case .upsell:
            UpsellCard(onPro: { show(.paywall) }, onClose: close)
        case .proRequired:
            ProRequiredCard(onPro: { show(.paywall) }, onClose: close)
        case .settings:
            SettingsCard(onProRequired: { show(.proRequired) }, onCredits: { show(.credits) }, onToast: { toast = $0 }, onClose: close)
        case .credits:
            CreditsCard(onClose: { show(.settings) })
        }
    }

    private func dismissable(_ card: RoomCard) -> Bool {
        switch card {
        case .result, .stopConfirm: false
        default: true
        }
    }

    // MARK: State

    /// The oven's haptics: a firm tap when a session or break starts, a light one when it is
    /// cancelled or ended early, success when it finishes, a warning when it burns.
    private func timerFeedback(_ old: TimerState.Kind, _ new: TimerState.Kind) -> SensoryFeedback? {
        switch (old, new) {
        case (_, .finished): .success
        case (_, .failed): .warning
        case (.idle, .focusing), (.idle, .resting): .impact(weight: .medium)
        case (.focusing, .idle), (.resting, .idle): .impact(weight: .light)
        default: nil
        }
    }

    private var isFocusing: Bool { timer.state.isFocusing }

    /// Settings has no card of its own, so the room's pills, bubble and bottom bar step out of
    /// the way while its boards are up and nothing shows through above or below them.
    private var settingsUp: Bool {
        if case .settings = card { true } else { false }
    }

    /// The room dims while a session runs and while the focus timer is being set, so the timer
    /// device and the countdown are all that stand out. A break keeps the room bright.
    private var isDimmed: Bool {
        if isFocusing { return true }
        if case .setup(.focus) = mode, timer.state.session == nil { return true }
        return false
    }

    private var bubble: String {
        let line: String = switch timer.state {
        case .running(let session): session.phase == .focus ? RoomCopy.focusing : RoomCopy.breakRunning
        case .finished: RoomCopy.finished
        case .failed: RoomCopy.failed
        case .idle:
            switch mode {
            case .home: RoomCopy.idle
            case .setup(let phase): phase == .focus ? RoomCopy.focusSetup : RoomCopy.breakSetup
            case .breakPrompt: RoomCopy.breakPrompt
            case .decorate: RoomCopy.decorate
            }
        }
        return RoomCopy.fill(line, name: room.petName)
    }

    private var pose: Pose {
        switch timer.state {
        case .running(let session): session.phase == .focus ? .baking : .sleepy
        case .finished: .happy
        case .failed: .burnt
        case .idle:
            switch mode {
            case .home: idlePose
            case .setup: .idle
            case .breakPrompt: .happy
            case .decorate: .think
            }
        }
    }

    private func show(_ next: RoomCard) {
        card = next
    }

    private func close() {
        card = nil
    }

    private func openShop() {
        card = nil
        showsShop = true
    }

    private func start(_ phase: TimerPhase, minutes: Int) {
        mode = .home
        Task {
            if phase == .focus {
                await timer.startFocus(minutes: minutes)
            } else {
                await timer.startBreak(minutes: minutes)
            }
        }
    }

    private func finishResult() {
        let finished = timer.state.kind == .finished
        timer.acknowledge()
        close()
        mode = finished ? .breakPrompt : .home
    }

    private func choose(_ item: DecorItem) {
        if room.owns(item) {
            room.place(item)
            moved += 1
            close()
            toast = "\(item.name) IS IN PLACE!"
        } else {
            show(.purchase(item.id))
        }
    }

    private func buy(_ item: DecorItem) {
        if room.buy(item) {
            SoundEffects.play(.purchase, enabled: room.state.sounds)
            bought += 1
            close()
            toast = "\(item.name) IS IN PLACE!"
        } else {
            show(.notEnough(item.id))
        }
    }
}
