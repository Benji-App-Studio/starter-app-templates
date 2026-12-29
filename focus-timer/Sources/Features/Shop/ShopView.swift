import SwiftUI

/// The full-screen shop on strawberry wallpaper: the treat pills, a Pro banner, and three shelves
/// of furniture, looks and rooms. Tapping something owned puts it to use; anything else asks first.
struct ShopView: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Leaves the shop for the timer, to bake more.
    let onFocus: () -> Void
    @State private var section = ShopSection.furniture
    @State private var card: ShopCard?
    @State private var toast: String?
    /// Counts owned things put to use; buying plays success instead.
    @State private var used = 0
    @State private var bought = 0

    private static let columns = [GridItem(.flexible(), spacing: Theme.Spacing.md), GridItem(.flexible(), spacing: Theme.Spacing.md)]

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("SHOP")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.onSky)
                    .accessibilityAddTraits(.isHeader)
                if !model.entitled {
                    ProBanner { card = .paywall }
                }
                InkSegments(options: ShopSection.allCases.map { ($0, $0.title) }, selection: $section)
                LazyVGrid(columns: Self.columns, spacing: Theme.Spacing.md) {
                    ForEach(section.wares) { ware in
                        WareTile(ware: ware, inUse: inUse(ware), ready: room.owns(ware) ? ready(ware) : nil) { tap(ware) }
                    }
                }
                .id(section)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            // Clear of the fade under the pills.
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: section)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top) {
            HStack(spacing: Theme.Spacing.xs) {
                CurrencyPill(currency: .cookies, amount: room.state.cookies, onPlus: focus)
                CurrencyPill(currency: .pies, amount: room.state.pies, onPlus: { card = .paywall })
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            .background(alignment: .top) {
                // Scrolled tiles fade out under the pills instead of running through them.
                VStack(spacing: 0) {
                    Theme.shopBackground
                    LinearGradient(colors: [Theme.shopBackground, Theme.shopBackground.opacity(0)], startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Spacing.lg)
                }
                .padding(.bottom, -Theme.Spacing.lg)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        }
        .safeAreaInset(edge: .bottom) {
            // Closing sits under the thumb, centred, the way the room's cards close.
            CloseButton { dismiss() }
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity)
                .background(alignment: .bottom) {
                    LinearGradient(colors: [Theme.shopBackground.opacity(0), Theme.shopBackground], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
        }
        .background(ShopPattern())
        .overlay {
            if let card {
                ZStack {
                    Theme.scrim.ignoresSafeArea().onTapGesture { self.card = nil }
                    cardView(card)
                        .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                        .accessibilityAddTraits(.isModal)
                }
                .transition(.opacity)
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
        .animation(Motion.card, value: card)
        .animation(Motion.card, value: toast)
        .sensoryFeedback(.success, trigger: bought)
        .sensoryFeedback(.impact(weight: .light), trigger: used)
        .sensoryFeedback(.warning, trigger: card) { _, new in
            if case .notEnough = new { true } else { false }
        }
    }

    @ViewBuilder
    private func cardView(_ card: ShopCard) -> some View {
        switch card {
        case .purchase(let ware):
            PurchaseCard(ware: ware, onBuy: { buy(ware) }, onCancel: { self.card = nil })
        case .notEnough(let ware):
            NotEnoughCard(ware: ware, onFocus: focus, onPro: { self.card = .paywall }, onClose: { self.card = nil })
        case .paywall:
            PaywallCard { self.card = nil }
        }
    }

    private func inUse(_ ware: Ware) -> String? {
        switch ware {
        case .item(let item): room.item(in: item.slot, of: room.state.place) == item ? "IN ROOM" : nil
        case .skin(let skin): room.skin == skin ? "WEARING" : nil
        case .place(let place): room.state.place == place ? "LIVING HERE" : nil
        }
    }

    private func ready(_ ware: Ware) -> String {
        switch ware {
        case .item: "PUT IN ROOM"
        case .skin: "WEAR"
        case .place: "MOVE IN"
        }
    }

    private func tap(_ ware: Ware) {
        guard room.owns(ware) else {
            card = .purchase(ware)
            return
        }
        guard inUse(ware) == nil, room.buy(ware) else { return }
        used += 1
        SoundEffects.play(.place, enabled: room.state.sounds)
        say(ware)
    }

    private func buy(_ ware: Ware) {
        guard room.buy(ware) else {
            card = .notEnough(ware)
            return
        }
        SoundEffects.play(.buy, enabled: room.state.sounds)
        bought += 1
        card = nil
        say(ware)
    }

    private func say(_ ware: Ware) {
        toast = switch ware {
        case .item: "HOORAY, \(ware.name)!"
        case .skin: "\(room.petName) IS WEARING \(ware.name)!"
        case .place: "WELCOME TO THE \(ware.name)!"
        }
    }

    private func focus() {
        dismiss()
        onFocus()
    }
}
