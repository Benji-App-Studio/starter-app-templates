import SwiftUI

/// The one screen of the app: the pet's room under the sky. Everything else is a cream card over
/// the dimmed room, or the full-screen shop and book. The bottom of the screen follows the timer:
/// the home bar, the timer device, the countdown, the break question or the decorate tray.
struct RoomView: View {
    @Environment(RoomStore.self) private var room
    @Environment(FocusTimer.self) private var timer
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mode: RoomMode = .home
    @State private var card: RoomCard?
    @State private var page: RoomPage?
    @State private var toast: String?
    /// The room on show. It can be one that is still locked; the pet stays in `room.state.place`.
    @State private var viewing = RoomPlace.bakery
    @State private var movedForward = true
    /// The spot in hand in decorate mode, and a piece on trial there that is not owned yet.
    @State private var slot = RoomSlot.rug
    @State private var trying: DecorItem?
    /// The pet's answer to a tap, for a moment.
    @State private var tapLine: String?
    /// Treats on their way from the result card to the pills.
    @State private var flying: Reward?
    @State private var pills: [Currency: CGPoint] = [:]
    /// The Pro card during a break shows once per launch, never every break.
    @State private var upsellShown = false
    /// One haptic per outcome: a purchase, furniture moved in or out, a poke at the pet or a piece.
    @State private var bought = 0
    @State private var moved = 0
    @State private var pokes = 0
    @State private var landed = 0

    var body: some View {
        ZStack {
            scene
                .ignoresSafeArea(.keyboard)
            cardLayer
            if let flying {
                TreatFlight(reward: flying, targets: pills, onLanded: land)
            }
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
        .fullScreenCover(item: $page) { page in
            switch page {
            // A cover starts from the system's text size, so each one sets the app's limit again.
            case .shop: ShopView(onFocus: setUpFocus).dynamicTypeSize(...Theme.Typeface.limit)
            case .book: BookView().dynamicTypeSize(...Theme.Typeface.limit)
            }
        }
        .sensoryFeedback(trigger: timer.state.kind, timerFeedback)
        .sensoryFeedback(.success, trigger: bought)
        .sensoryFeedback(.impact(weight: .light), trigger: moved)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: pokes)
        .sensoryFeedback(.impact(weight: .light), trigger: landed)
        .sensoryFeedback(.warning, trigger: card) { _, new in
            if case .notEnough = new { true } else { false }
        }
        .onChange(of: timer.state.kind, initial: true) { old, kind in timerMoved(from: old, to: kind) }
        .onChange(of: timer.breaksDone) {
            toast = RoomCopy.breakOver
            SoundEffects.play(.place, enabled: room.state.sounds)
        }
        .onChange(of: room.state.place) { _, place in show(place) }
        .onAppear {
            viewing = room.state.place
            if !room.state.gifted, timer.state == .idle { card = .gift }
        }
    }

    // MARK: Scene

    /// The sky, the top bar, the room and the bottom area. It ignores the keyboard so the room
    /// never squeezes while a card's field is focused.
    private var scene: some View {
        VStack(spacing: Theme.Spacing.sm) {
            topBar
                .opacity(settingsUp ? 0 : 1)
            SpeechBubble(text: bubble, plain: isDimmed)
                .padding(.horizontal, Theme.Spacing.gutter)
                // A toast takes the bubble's place for its moment; the two never stack.
                .opacity(toast == nil && !settingsUp ? 1 : 0)
                .animation(Motion.card, value: toast)
                .accessibilityHidden(toast != nil)
            stage
                .frame(maxHeight: .infinity)
            bottom
                .opacity(settingsUp ? 0 : 1)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(minHeight: Theme.Size.bottomArea, alignment: .bottom)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.Typeface.sceneLimit)
        .accessibilityHidden(card != nil)
        .background {
            ZStack {
                SkyBackground(clouds: !isDimmed)
                if isDimmed {
                    Theme.focusTint.ignoresSafeArea().transition(.opacity)
                    NightStars().transition(.opacity)
                }
            }
            .animation(Motion.tint, value: isDimmed)
        }
    }

    @ViewBuilder
    private var topBar: some View {
        if let session = timer.state.session, isFocusing {
            FocusTopBar(tag: session.tag, onTag: { show(.tags) }, onSounds: { show(.sounds) })
                .transition(.opacity)
        } else {
            RoomTopBar(
                held: held, isDark: isDimmed, onCookies: setUpFocus, onPies: { show(.paywall) }, onSounds: { show(.sounds) },
                onPill: { pills[$0] = $1 }
            )
            .modifier(Dimmed(on: isDimmed))
            .transition(.opacity)
        }
    }

    /// The room on show, with the pet in it or, while the oven is on, in front of it.
    private var stage: some View {
        ZStack {
            RoomArt(
                place: viewing,
                items: shownItems,
                pet: petInRoom ? (room.skin, pose) : nil,
                isDark: isDimmed,
                slot: mode == .decorate && timer.state.session == nil ? slot : nil,
                onSlot: pick,
                onItem: poke,
                onPet: pokePet
            )
            .saturation(isHome ? 1 : 0.35)
            .id(viewing)
            .transition(Motion.carouselTransition(forward: movedForward, reduceMotion: reduceMotion))
            .animation(Motion.step, value: shownItems)
            .padding(.horizontal, Theme.Spacing.xs)
            if !isHome {
                lockedSign.transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            if isFocusing, let session = timer.state.session {
                baker(session)
                    .transition(Motion.popTransition(from: Motion.placeFrom, reduceMotion: reduceMotion))
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .bottom) {
            if case .setup(let phase) = mode, timer.state.session == nil {
                TimerSetupPanel(phase: phase, onTag: { show(.tags) }, onSounds: { show(.sounds) }, onLocked: { show(.proRequired) })
                    .transition(Motion.cardTransition(reduceMotion: reduceMotion))
            } else if mode == .home, timer.state == .idle, !settingsUp {
                RoomSwitcher(place: viewing, onMove: move)
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: viewing)
        .contentShape(Rectangle())
        .simultaneousGesture(swipe)
    }

    /// The pet at its table in the oven's light. It takes its size from the room, so a short phone
    /// gets a smaller pet and the clock and buttons always stay on the screen.
    private func baker(_ session: TimerSession) -> some View {
        GeometryReader { proxy in
            let size = min(Theme.Size.focusPet, proxy.size.height * Theme.Size.focusPetShare)
            PetView(skin: room.skin, pose: pose, size: size)
                .background { OvenGlow(isOn: !session.isPaused, pet: size) }
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }

    private var lockedSign: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "lock.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(Theme.coral)
                .padding(Theme.Spacing.md)
                .background(Circle().fill(Theme.cream))
                .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
                .accessibilityHidden(true)
            if let price = viewing.price {
                Button { show(.purchase(.place(viewing))) } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("OPEN FOR")
                        PriceTag(price: price)
                    }
                }
                .buttonStyle(.compact(.honey))
            }
        }
    }

    /// A sideways swipe over the room turns to its neighbour.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30).onEnded { drag in
            guard mode == .home, timer.state == .idle, card == nil,
                  abs(drag.translation.width) > abs(drag.translation.height) * 1.5 else { return }
            if let place = drag.translation.width < 0 ? viewing.next : viewing.previous { move(place) }
        }
    }

    // MARK: Bottom

    @ViewBuilder
    private var bottom: some View {
        if let session = timer.state.session {
            if session.phase == .focus {
                runningBar(session, onStop: { show(.stopConfirm) })
            } else {
                HStack(alignment: .bottom) {
                    ArtButton(art: "icon-shop", size: Theme.Size.stackIcon, label: "Shop") { open(.shop) }
                    runningBar(session, onStop: timer.stop)
                    ArtButton(art: "icon-settings", size: Theme.Size.stackIcon, label: "Settings") { show(.settings) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
        } else {
            switch mode {
            case .home:
                RoomHomeBar(
                    onBook: { open(.book) },
                    onShop: { open(.shop) },
                    onFocus: setUpFocus,
                    onDecorate: decorate,
                    onPet: { show(.editPet) },
                    onSettings: { show(.settings) }
                )
            case .setup(let phase):
                SetupButtons(
                    onStart: { start(phase) },
                    onBack: { mode = .home }
                )
            case .breakPrompt:
                BreakPromptBar(onYes: { mode = .setup(.rest) }, onNo: { mode = .home })
            case .decorate:
                DecorateTray(slot: slot, trying: trying, onPick: tryOn, onBuy: buyPiece, onDone: stopDecorating)
            }
        }
    }

    private func runningBar(_ session: TimerSession, onStop: @escaping () -> Void) -> some View {
        RunningBar(
            session: session,
            onCancel: { timer.cancel() },
            onPause: { timer.pause() },
            onResume: { Task { await timer.resume() } },
            onStop: onStop,
            onTakeOut: { timer.takeOut() }
        )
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
        case .gift:
            GiftCard(onOpen: openGift)
        case .stopConfirm:
            StopConfirmCard(name: room.petName, onKeep: close, onStop: { timer.stop(); close() })
        case .result:
            ResultCard(state: timer.state, onDone: finishResult)
        case .tags:
            TagCard(selected: isFocusing ? timer.state.session?.tag : room.state.tag, onPick: pickTag, onClose: close)
        case .sounds:
            SoundCard(onClose: close)
        case .purchase(let ware):
            PurchaseCard(ware: ware, onBuy: { buy(ware) }, onCancel: close)
        case .notEnough(let ware):
            NotEnoughCard(ware: ware, onFocus: setUpFocus, onPro: { show(.paywall) }, onClose: close)
        case .editPet:
            EditPetCard(onShop: { open(.shop) }, onClose: close)
        case .paywall:
            PaywallCard(onClose: close)
        case .upsell:
            UpsellCard(onPro: { show(.paywall) }, onClose: close)
        case .proRequired:
            ProRequiredCard(onPro: { show(.paywall) }, onClose: close)
        case .settings:
            SettingsCard(
                onSounds: { show(.sounds) }, onProRequired: { show(.proRequired) }, onCredits: { show(.credits) },
                onToast: { toast = $0 }, onClose: close
            )
        case .credits:
            CreditsCard(onClose: { show(.settings) })
        }
    }

    private func dismissable(_ card: RoomCard) -> Bool {
        switch card {
        case .result, .stopConfirm, .gift: false
        default: true
        }
    }

    // MARK: State

    private var isFocusing: Bool { timer.state.isFocusing }
    /// The room on show is one the pet can live in.
    private var isHome: Bool { room.owns(.place(viewing)) }

    /// The pet leaves the room to bake in front of it and to look over the timer device, and it never
    /// enters a locked room.
    private var petInRoom: Bool {
        if case .setup = mode, timer.state.session == nil { return false }
        return !isFocusing && isHome
    }

    /// Settings has no card of its own, so the room's pills, bubble and bottom bar step out of
    /// the way while its boards are up and nothing shows through above or below them.
    private var settingsUp: Bool { card == .settings }

    /// The room dims while a session runs and while the focus timer is being set, so the timer
    /// device and the countdown are all that stand out. A break keeps the room bright.
    private var isDimmed: Bool {
        isFocusing || (mode == .setup(.focus) && timer.state.session == nil)
    }

    /// The room's furniture, with the piece on trial in its spot.
    private var shownItems: [DecorItem] {
        let items = room.items(in: viewing)
        guard let trying else { return items }
        return items.filter { $0.slot != trying.slot } + [trying]
    }

    /// Treats that are in the wallet but not yet shown on the pills: the batch on the result card,
    /// then the ones in the air.
    private var held: Reward {
        if case .finished(_, let reward) = timer.state { return reward }
        return flying ?? Reward(cookies: 0, pies: 0)
    }

    private var bubble: String {
        let line: String = switch timer.state {
        case .running(let session):
            if session.isPaused { RoomCopy.paused }
            else if session.isOvertime { RoomCopy.extra }
            else if session.phase == .focus { RoomCopy.focusing }
            else { RoomCopy.breakRunning }
        case .finished: RoomCopy.finished
        case .failed: RoomCopy.failed
        case .idle:
            switch mode {
            case .home: tapLine ?? (isHome ? RoomCopy.idle : RoomCopy.lockedPlace)
            case .setup(let phase): phase == .focus ? RoomCopy.focusSetup : RoomCopy.breakSetup
            case .breakPrompt: RoomCopy.breakPrompt
            case .decorate: trying?.name ?? RoomCopy.decorate
            }
        }
        return RoomCopy.fill(line, name: room.petName)
    }

    private var pose: Pose {
        switch timer.state {
        case .running(let session):
            if session.phase == .rest || session.isPaused { .sleepy } else if session.isOvertime { .happy } else { .baking }
        case .finished: .happy
        case .failed: .burnt
        case .idle:
            switch mode {
            case .home: tapLine == nil ? .idle : .happy
            case .setup: .idle
            case .breakPrompt: .happy
            case .decorate: trying == nil ? .idle : .happy
            }
        }
    }

    /// The oven's haptics: a firm tap when a session or break starts, a light one when it is
    /// cancelled or ended early, success when it finishes, a warning when it burns.
    private func timerFeedback(_ old: TimerState.Kind, _ new: TimerState.Kind) -> SensoryFeedback? {
        switch (old, new) {
        case (.extra, .finished): .impact(weight: .medium)
        case (_, .finished), (_, .extra): .success
        case (_, .failed): .warning
        case (.idle, .focusing), (.idle, .resting): .impact(weight: .medium)
        case (.focusing, .idle), (.resting, .idle): .impact(weight: .light)
        default: nil
        }
    }

    private func timerMoved(from old: TimerState.Kind, to kind: TimerState.Kind) {
        switch kind {
        case .extra:
            // On launch old and new are the same: the bell rang while the app was closed.
            if old != .extra { SoundEffects.play(.done, enabled: room.state.sounds) }
            if card == .stopConfirm { close() }
        case .finished:
            card = .result
            if old != .extra { SoundEffects.play(.done, enabled: room.state.sounds) }
        case .failed:
            card = .result
            SoundEffects.play(.burnt, enabled: room.state.sounds)
        case .resting where !model.entitled && !upsellShown:
            upsellShown = true
            card = .upsell
        case .idle, .focusing, .resting:
            break
        }
    }

    // MARK: Moves

    private func show(_ next: RoomCard) { card = next }
    private func close() { card = nil }

    private func open(_ next: RoomPage) {
        card = nil
        page = next
    }

    private func setUpFocus() {
        card = nil
        guard timer.state.session == nil else { return }
        show(room.state.place)
        mode = .setup(.focus)
    }

    private func start(_ phase: TimerPhase) {
        mode = .home
        Task {
            if phase == .focus {
                await timer.startFocus(minutes: room.state.focusMinutes, tag: room.state.tag)
            } else {
                await timer.startBreak(minutes: room.state.breakMinutes)
            }
        }
    }

    private func pickTag(_ tag: String?) {
        room.state.tag = tag
        timer.retag(tag)
        close()
    }

    private func finishResult() {
        if case .finished(_, let reward) = timer.state {
            if reduceMotion { landed += 1 } else { flying = reward }
            mode = .breakPrompt
        } else {
            mode = .home
        }
        timer.acknowledge()
        close()
    }

    private func land() {
        flying = nil
        landed += 1
        SoundEffects.play(.place, enabled: room.state.sounds)
    }

    /// The gift goes into the wallet, flies to its pill, and the tray opens on a first spot.
    private func openGift() {
        room.state.gifted = true
        room.earn(Economy.welcomeGift)
        if !reduceMotion { flying = Economy.welcomeGift }
        close()
        decorate()
    }

    /// Turns to a room, sliding in from its side.
    private func show(_ place: RoomPlace) {
        guard place != viewing else { return }
        movedForward = place == viewing.next
        viewing = place
    }

    private func move(_ place: RoomPlace) {
        tapLine = nil
        show(place)
        if isHome { room.state.place = place }
        moved += 1
    }

    private func decorate() {
        show(room.state.place)
        slot = RoomSlot.allCases.first { room.item(in: $0, of: room.state.place) == nil && $0 != .garland } ?? .rug
        trying = nil
        mode = .decorate
    }

    private func stopDecorating() {
        trying = nil
        mode = .home
    }

    private func pick(_ next: RoomSlot) {
        trying = nil
        slot = next
    }

    /// Puts an owned piece in its spot, tries a new one on, or empties the spot.
    private func tryOn(_ item: DecorItem?) {
        guard let item else {
            trying = nil
            room.clear(slot, in: room.state.place)
            moved += 1
            return
        }
        if room.owns(.item(item)) {
            trying = nil
            room.put(item, in: room.state.place)
        } else {
            trying = item
        }
        moved += 1
        SoundEffects.play(.place, enabled: room.state.sounds)
    }

    private func buyPiece(_ item: DecorItem) {
        if buy(.item(item)) { trying = nil }
    }

    @discardableResult
    private func buy(_ ware: Ware) -> Bool {
        guard room.buy(ware) else {
            show(.notEnough(ware))
            return false
        }
        SoundEffects.play(.buy, enabled: room.state.sounds)
        bought += 1
        close()
        toast = if case .place(let place) = ware { "WELCOME TO THE \(place.name)!" } else { "HOORAY, \(ware.name)!" }
        return true
    }

    private func poke() {
        guard timer.state.session == nil, mode == .home else { return }
        pokes += 1
        SoundEffects.play(.place, enabled: room.state.sounds)
    }

    private func pokePet() {
        guard timer.state == .idle, mode == .home else { return }
        poke()
        let line = RoomCopy.taps.filter { $0 != tapLine }.randomElement() ?? RoomCopy.taps[0]
        tapLine = line
        Task {
            try? await Task.sleep(for: Motion.tapStay)
            if tapLine == line { tapLine = nil }
        }
    }
}
