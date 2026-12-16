import SwiftUI

/// The full-screen shop on strawberry wallpaper: the treat pills, a Pro banner, and the pet's
/// looks in two columns. Buying spends pies; owned looks can be worn from here.
struct ShopView: View {
    @Environment(RoomStore.self) private var room
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsPaywall = false
    @State private var short: Skin?
    @State private var toast: String?
    /// Counts looks put on from the owned ones; buying one plays success instead.
    @State private var worn = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("SHOP")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.onSky)
                    .accessibilityAddTraits(.isHeader)
                if !model.entitled {
                    ProBanner { showsPaywall = true }
                }
                Text("~ LOOKS FOR \(room.petName) ~")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onSky)
                    .multilineTextAlignment(.center)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.md), GridItem(.flexible(), spacing: Theme.Spacing.md)], spacing: Theme.Spacing.md) {
                    ForEach(Catalog.skins) { skin in
                        SkinTile(skin: skin, owned: room.owns(skin), wearing: room.skin == skin) { tap(skin) }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .safeAreaInset(edge: .top) {
            HStack(spacing: Theme.Spacing.xs) {
                CurrencyPill(currency: .cookies, amount: room.state.cookies, onPlus: { dismiss() })
                CurrencyPill(currency: .pies, amount: room.state.pies, onPlus: { showsPaywall = true })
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
            if showsPaywall {
                ZStack {
                    Theme.scrim.ignoresSafeArea().onTapGesture { showsPaywall = false }
                    PaywallCard { showsPaywall = false }
                        .transition(Motion.cardTransition(reduceMotion: reduceMotion))
                        .accessibilityAddTraits(.isModal)
                }
                .transition(.opacity)
            } else if let short {
                ZStack {
                    Theme.scrim.ignoresSafeArea().onTapGesture { self.short = nil }
                    ShortOfPiesCard(skin: short, onPro: { self.short = nil; showsPaywall = true }, onClose: { self.short = nil })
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
        .animation(Motion.card, value: showsPaywall)
        .animation(Motion.card, value: short)
        .animation(Motion.card, value: toast)
        .sensoryFeedback(.success, trigger: room.state.ownedSkins) { old, new in new.count > old.count }
        .sensoryFeedback(.selection, trigger: worn)
        .sensoryFeedback(.warning, trigger: short) { _, new in new != nil }
    }

    private func tap(_ skin: Skin) {
        if room.owns(skin) {
            if room.state.skin != skin.id { worn += 1 }
            room.state.skin = skin.id
            toast = "\(room.petName) IS WEARING \(skin.name)!"
        } else if room.buy(skin) {
            room.state.skin = skin.id
            toast = "NEW LOOK: \(skin.name)!"
        } else {
            short = skin
        }
    }
}
