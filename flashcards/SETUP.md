# Make Recallo yours: accounts, database, events and paywall

Recallo runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
This guide turns the copy into your own app. It is written for you and for your coding agent (Claude Code, Codex, Cursor).

| Step | What you get | You need |
|---|---|---|
| [1. App Store Connect](#1-app-store-connect) | Your app and its products, with your prices | An Apple Developer account |
| [2. Superwall](#2-superwall-the-real-paywall) | The same paywall, real, and changeable without a new app version | A Superwall account |
| [3. Supabase](#3-supabase-your-database) | What people save, in your own database | A Supabase account |
| [4. Mixpanel](#4-mixpanel-your-events) | Where people stop in the onboarding, and who pays | A Mixpanel account |
| [5. Last check](#5-last-check) | Proof that it works on your phone | Your iPhone |

Do the steps in this order: the code of each step uses the code of the step before. While Apple checks your account you can already make the other
accounts and the tables. A service without a key is off, so the app also works when you stop after any step.

**Give this to your agent:**

> Read `SETUP.md` and `AGENTS.md`. Do step 1 with me, then wait. Before you create, publish or change anything in one of my
> accounts, show me what it will be and wait for my yes. Never ask me for a password or a secret key in the chat: tell me
> where to paste it. After each step build the app, in Xcode or with
> `xcodebuild -scheme Recallo -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
> `scripts/check.sh` works only until step 2: it does not know the packages that come then.

Files that go with this guide: [`setup/supabase.sql`](setup/supabase.sql) (the tables),
[`setup/superwall-prompt.md`](setup/superwall-prompt.md) (builds the paywall) and [`setup/paywall/`](setup/paywall) (pictures of it).

## 1. App Store Connect

1. **Account and app.** Follow [Set up App Store Connect](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-setup.md).
   The bundle id must be the one in `Config/App.xcconfig`.
2. **Paid Apps agreement.** In App Store Connect › Business, accept it and fill in the bank and tax forms. Until it says
   *Active*, every paywall stays without prices.
3. **Products.** Follow [Create subscriptions](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-asc-subscriptions.md)
   with the table below. The ids are permanent, so read them twice. The prices are only the examples from the practice paywall: choose yours.

| Plan | Product id | Kind | Length | Free trial | Example price | In the app |
|---|---|---|---|---|---|---|
| Monthly | `pro_monthly` | subscription | 1 month | none | $4.99 | `$rc_monthly` |
| Yearly (chosen first) | `pro_yearly` | subscription | 1 year | 3 days | $29.99 | `$rc_annual` |
| Lifetime | `pro_lifetime` | non-consumable | for ever | none | $74.99 | `$rc_lifetime` |

Put the two subscriptions in one subscription group. Lifetime is not a subscription: make it under **In-App Purchases**, as a *Non-Consumable*.
The free trial is an introductory offer of the type *Free* on the yearly product. The last column is the plan's name in `PaywallConfig.swift`.

Someone who pays for a plan and then buys Lifetime still has to cancel the plan. The App Store does not do it for them, so answer that question on your support page.

**Check:** all three products say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the paywall is drawn by `CustomPaywall.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the free app. Free without paying: all studying, 5 own decks and 2 folders (`ProLimits.swift`), the six free starter decks,
the speeds `fast` and `general`, and the card style `classic` with the font `system`. Starter decks do not count as own decks, and the language that a person picks in the onboarding is free for them.
Locked: more decks and folders, the other nine starter decks, the speeds `language` and `medical`, the other styles and fonts, and Autoplay.

More about each part: [Set up a Superwall paywall](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md).
Where that page says `premium`, use `pro`: it is the name this app looks for.

**In your Superwall account**

1. Make an account at [superwall.com](https://superwall.com) and add your iOS app with its bundle id.
2. [Connect App Store Connect](https://superwall.com/docs/dashboard/dashboard-settings/app-store-connect-keys), so that Superwall can read your products and prices.
3. Make one entitlement with the id `pro`. [Add the products](https://superwall.com/docs/dashboard/products) from step 1 and give `pro` to every one of them.
4. Make a new empty paywall and open it in the editor. Then **build it with our prompt**:
   1. In the editor open **AI Chat**, click the agent connection, choose your agent, and run the command it shows ([how this works](https://superwall.com/docs/agents/editor-mcp)).
   2. Open your agent in this app's folder, paste the pairing line from Superwall, and then the whole of [`setup/superwall-prompt.md`](setup/superwall-prompt.md).
   3. Compare the result with the pictures in [`setup/paywall/`](setup/paywall), in light and in dark. Ask for corrections until they match.
   4. [Publish](https://superwall.com/docs/dashboard/dashboard-creating-paywalls/paywall-editor-publishing) it.

5. Make one campaign, "Main", with the two placements below. Give it your paywall, for everyone without the `pro` entitlement, at 100%.

| Placement | When it shows | In the code |
|---|---|---|
| `onboarding_complete` | Once, as a full page after the onboarding | `RootView.swift` |
| `locked_content` | Anything locked, and the Premium card in Settings, as a sheet | `ProSheet.swift`, opened with `Router.askForPro` |

**In the app**

Your key: in Superwall open Settings › Keys and copy the **public API key** (it starts with `pk_`). It is made to be inside an app. Paste it yourself
into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)). Without the key the app goes back to practice purchases.

RevenueCat leaves the app in this step, because Superwall now does the buying, the trial check and Restore. Two services that both decide who has paid would disagree.

### Your keys

Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`. Git ignores that file. Put these lines in it, and paste each value yourself:

```
SUPERWALL_API_KEY = pk_your_public_key
MIXPANEL_TOKEN = your_project_token
SUPABASE_HOST = yourproject.supabase.co
SUPABASE_KEY = sb_publishable_your_key
```

`SUPABASE_HOST` has no `https://`, because an xcconfig file reads `//` as a comment. All four values may be inside an app. Anything called *secret* or
*service role* may not: never put one in this project or in a chat.

The app reads them through two files. Make these two changes, then run `xcodegen generate` (`brew install xcodegen` the first time).
They prepare all three services at once; the ones without a key stay off.

**Change `Config/App.xcconfig`**

```diff
--- a/Config/App.xcconfig
+++ b/Config/App.xcconfig
@@ -20,5 +20,8 @@ ACCENT_DARK = 9B85FF
 
-// RevenueCat public iOS key. Put it in Secrets.xcconfig (git-ignored, copy Secrets.example.xcconfig).
-// With no key the app uses a built-in mock purchase, so everything runs out of the box.
-REVENUECAT_API_KEY =
+// Public keys of your services. Paste the values into Secrets.xcconfig (git-ignored, copy Secrets.example.xcconfig).
+// Keep these lines above the include: it puts your values in. An empty key turns that service off.
+SUPERWALL_API_KEY =
+MIXPANEL_TOKEN =
+SUPABASE_HOST =
+SUPABASE_KEY =
 #include? "Secrets.xcconfig"
```

**Change `project.yml`**

```diff
--- a/project.yml
+++ b/project.yml
@@ -10,7 +10,13 @@ configFiles:
   Release: Config/App.xcconfig
 packages:
-  RevenueCat:
-    url: https://github.com/RevenueCat/purchases-ios-spm
-    from: "5.0.0"
+  Superwall:
+    url: https://github.com/superwall/Superwall-iOS
+    from: "4.20.0"
+  Mixpanel:
+    url: https://github.com/mixpanel/mixpanel-swift
+    from: "6.3.0"
+  Supabase:
+    url: https://github.com/supabase/supabase-swift
+    from: "2.56.0"
 targets:
   Recallo:
@@ -20,8 +26,10 @@ targets:
       - path: Sources
     dependencies:
-      - package: RevenueCat
-        product: RevenueCat
-      - package: RevenueCat
-        product: RevenueCatUI
+      - package: Superwall
+        product: SuperwallKit
+      - package: Mixpanel
+        product: Mixpanel
+      - package: Supabase
+        product: Supabase
     info:
       path: Sources/Resources/Info.plist
@@ -30,5 +38,8 @@ targets:
         CFBundleShortVersionString: $(MARKETING_VERSION)
         CFBundleVersion: $(CURRENT_PROJECT_VERSION)
-        RevenueCatAPIKey: $(REVENUECAT_API_KEY)
+        SuperwallAPIKey: $(SUPERWALL_API_KEY)
+        MixpanelToken: $(MIXPANEL_TOKEN)
+        SupabaseHost: $(SUPABASE_HOST)
+        SupabaseKey: $(SUPABASE_KEY)
         SupportEmail: $(SUPPORT_EMAIL)
         TermsURL: $(TERMS_URL)
```

`Analytics.swift` is the file for Mixpanel. It comes now because the paywall reports to it. Without a token it sends nothing.

**New file `Sources/Services/Analytics.swift`**

```swift
import Foundation
import Mixpanel

/// The only file that talks to Mixpanel. Without a token nothing is sent, so the app runs as before.
enum Analytics {
    /// Made at the first event, so it is ready however early that event comes.
    private static let mixpanel: MixpanelInstance? = {
        let token = (Bundle.main.object(forInfoDictionaryKey: "MixpanelToken") as? String ?? "").trimmingCharacters(in: .whitespaces)
        guard !token.isEmpty else { return nil }
        // A project in the EU or India also needs its server: MixpanelOptions(token: token, serverURL: "https://api-eu.mixpanel.com")
        let instance = Mixpanel.initialize(options: MixpanelOptions(token: token, trackAutomaticEvents: false))
        #if DEBUG
        instance.registerSuperProperties(["debug": true])
        #endif
        return instance
    }()

    static func track(_ event: String, _ properties: [String: any MixpanelType] = [:]) {
        mixpanel?.track(event: event, properties: properties)
    }

    /// The Supabase user id. Never a name or an email.
    static func identify(_ userID: UUID) {
        mixpanel?.identify(distinctId: userID.uuidString.lowercased())
    }
}
```

**New file `Sources/Purchases/ApplePurchases.swift`**

```swift
import StoreKit

/// What Apple says about this Apple Account, without Superwall between. A file of its own, because StoreKit and
/// Superwall use the same names for some types.
enum ApplePurchases {
    /// Everything this app sells opens all of it, so one purchase that Apple calls current is enough.
    static func hasPlan() async -> Bool {
        for await case .verified(let purchase) in StoreKit.Transaction.currentEntitlements where purchase.revocationDate == nil {
            return true
        }
        return false
    }

    /// Gets the purchases from the App Store again. iOS may ask for the password of the Apple Account.
    static func askAgain() async throws {
        try await AppStore.sync()
    }
}
```

**New file `Sources/Purchases/SuperwallPurchaseService.swift`**

```swift
import Foundation
import SuperwallKit

/// The only file that talks to Superwall: the subscription state, Restore, and the paywall's events for Mixpanel.
/// The paywall itself is `DashboardPaywall`. Superwall buys from inside it, so there are no plans to load here.
final class SuperwallPurchaseService: PurchaseService {
    private var onChange: (Bool) -> Void = { _ in }

    var supportsDashboardPaywall: Bool { true }

    /// Superwall is configured here, before the first screen, because `Superwall.shared` stops the app without it.
    init(apiKey: String) {
        Superwall.configure(apiKey: apiKey)
        Superwall.shared.delegate = self
    }

    func configure(onChange: @escaping (Bool) -> Void) {
        self.onChange = onChange
    }

    func isEntitled() async throws -> Bool {
        if await ApplePurchases.hasPlan() { return true }
        for await status in Superwall.shared.$subscriptionStatus.values where status != .unknown {
            return Self.isPro(status)
        }
        return false
    }

    /// Asks Apple, not Superwall. `Superwall.shared.restorePurchases()` shows its own alert when there is nothing to
    /// restore, and version 4.20.1 can stop the app there. Restore on the Superwall paywall itself is fine.
    func restore() async throws -> Bool {
        if await !ApplePurchases.hasPlan() { try await ApplePurchases.askAgain() }
        let active = await ApplePurchases.hasPlan()
        if active { Analytics.track("restore_completed") }
        return active
    }

    func plans() async throws -> [Plan] { [] }
    func purchase(_ planID: PlanID) async throws -> Bool { false }

    private static func isPro(_ status: SubscriptionStatus) -> Bool {
        guard case .active(let entitlements) = status else { return false }
        return entitlements.contains { $0.id == AppConfig.entitlementID }
    }
}

extension SuperwallPurchaseService: SuperwallDelegate {
    func subscriptionStatusDidChange(from oldValue: SubscriptionStatus, to newValue: SubscriptionStatus) {
        guard newValue != .unknown else { return }
        onChange(Self.isPro(newValue))
    }

    func handleSuperwallEvent(withInfo eventInfo: SuperwallEventInfo) {
        switch eventInfo.event {
        case .paywallOpen(let paywall):
            Analytics.track("paywall_viewed", ["placement": paywall.presentedByPlacementWithName ?? "", "paywall_name": paywall.name])
        case .paywallDecline(let paywall):
            Analytics.track("paywall_dismissed", ["placement": paywall.presentedByPlacementWithName ?? ""])
        case .freeTrialStart(let product, _):
            Analytics.track("trial_started", ["plan": product.productIdentifier])
        case .subscriptionStart(let product, _):
            Analytics.track("purchase_completed", ["plan": product.productIdentifier])
        case .nonRecurringProductPurchase(let product, _):
            Analytics.track("purchase_completed", ["plan": product.id])
        case .restoreComplete:
            Analytics.track("restore_completed")
        default:
            break
        }
    }
}
```

The next file replaces the one that is there.

**New file `Sources/Features/Paywall/DashboardPaywall.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard. It closes from its X and when the dashboard decides to show no paywall.
/// Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    let placement: String
    let reason: ProRequest.Reason
    let onClose: () -> Void

    /// What the page needs to answer the tap: the title, the benefit that goes first, and the box in front.
    private var params: [String: Any] {
        var params = ["headline": PaywallConfig.headline(for: reason)]
        if let first = PaywallConfig.benefits(for: reason).first { params["first_benefit"] = "\(first.id)" }
        if case .deck(let deck) = reason { params["deck"] = deck.id }
        return params
    }

    var body: some View {
        ZStack {
            ProgressView().tint(.white)
            SuperwallKit.PaywallView(
                placement: placement,
                params: params,
                onRequestDismiss: { _, result in
                    switch result {
                    // The root view and the Pro sheet both wait for this. They close the paywall and go on with the wish.
                    case .purchased, .restored: model.entitled = true
                    case .declined: onClose()
                    }
                },
                onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                onErrorView: { _ in PaywallFailed(onRetry: { attempt += 1 }, onClose: onClose) }
            )
            .id(attempt)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .background(Theme.today)
    }
}

/// Comes up from the bottom edge when the paywall could not load. Nobody is held here: the free app is one tap away.
private struct PaywallFailed: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false
    let onRetry: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PlansUnavailable(retry: onRetry)
            PrimaryButton(title: "Not now", look: .paper, action: onClose)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .offset(y: isUp || reduceMotion ? 0 : 600)
        .opacity(isUp || !reduceMotion ? 1 : 0)
        .animation(Motion.reduced(Motion.rise, reduceMotion: reduceMotion), value: isUp)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { isUp = true }
    }
}
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -2,8 +2,9 @@ import SwiftUI
 
 /// The soft paywall: a close button, Restore, three plans. Shown once after onboarding and from
-/// every Pro lock. With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard
-/// paywall is shown instead.
+/// every Pro lock. With a Superwall key the dashboard paywall is shown instead.
 struct PaywallView: View {
     @Environment(PurchaseStore.self) private var store
+    /// The name of this moment in the Superwall dashboard.
+    let placement: String
     var reason: ProRequest.Reason = .overview
     let onClose: () -> Void
@@ -11,5 +12,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
+            DashboardPaywall(placement: placement, reason: reason, onClose: onClose)
         } else {
             CustomPaywall(reason: reason, onClose: onClose)
```

**Change `Sources/Features/Paywall/ProSheet.swift`**

```diff
--- a/Sources/Features/Paywall/ProSheet.swift
+++ b/Sources/Features/Paywall/ProSheet.swift
@@ -16,5 +16,5 @@ private struct ProSheet: ViewModifier {
             .toast($toast, room: room)
             .sheet(item: $router[dynamicMember: request]) { wish in
-                PaywallView(reason: wish.reason) { router[keyPath: request] = nil }
+                PaywallView(placement: "locked_content", reason: wish.reason) { router[keyPath: request] = nil }
             }
             .onChange(of: model.entitled) { _, entitled in
```

**Change `Sources/RootView.swift`**

```diff
--- a/Sources/RootView.swift
+++ b/Sources/RootView.swift
@@ -10,5 +10,5 @@ struct RootView: View {
             switch stage {
             case .onboarding: OnboardingView()
-            case .paywall: PaywallView { model.paywallSeen = true }
+            case .paywall: PaywallView(placement: "onboarding_complete") { model.paywallSeen = true }
             case .app: MainView()
             }
```

**Change `Sources/Purchases/PurchaseServiceFactory.swift`**

```diff
--- a/Sources/Purchases/PurchaseServiceFactory.swift
+++ b/Sources/Purchases/PurchaseServiceFactory.swift
@@ -2,14 +2,9 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`, the mock otherwise.
     static func make() -> any PurchaseService {
-        let key = (Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? "")
+        let key = (Bundle.main.object(forInfoDictionaryKey: "SuperwallAPIKey") as? String ?? "")
             .trimmingCharacters(in: .whitespaces)
-        #if canImport(RevenueCat)
-        if !key.isEmpty {
-            return RevenueCatPurchaseService(apiKey: key)
-        }
-        #endif
-        return MockPurchaseService()
+        return key.isEmpty ? MockPurchaseService() : SuperwallPurchaseService(apiKey: key)
     }
 }
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -1,5 +1,5 @@
 import Foundation
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -12,5 +12,5 @@ protocol PurchaseService: AnyObject {
     /// The entitlement after restoring.
     func restore() async throws -> Bool
-    /// True when the paywall designed in the RevenueCat dashboard can be shown.
+    /// True when the paywall designed in the Superwall dashboard can be shown.
     var supportsDashboardPaywall: Bool { get }
 }
```

**Change `Sources/Purchases/PurchaseStore.swift`**

```diff
--- a/Sources/Purchases/PurchaseStore.swift
+++ b/Sources/Purchases/PurchaseStore.swift
@@ -17,5 +17,5 @@ final class PurchaseStore {
 
     var showsDashboardPaywall: Bool {
-        service.supportsDashboardPaywall && PaywallConfig.style == .revenueCat
+        service.supportsDashboardPaywall
     }
```

**Change `Sources/Config/PaywallConfig.swift`**

```diff
--- a/Sources/Config/PaywallConfig.swift
+++ b/Sources/Config/PaywallConfig.swift
@@ -3,6 +3,4 @@ import Foundation
 /// The soft paywall: shown once after onboarding with a close button, and again from any Pro lock.
 enum PaywallConfig {
-    /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
     static let benefits: [Benefit] = [
         Benefit(id: .starters, symbol: "books.vertical.fill", title: "Every starter deck in the library"),
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- **The paywall still answers the tap.** The app sends three values with the placement, and the page reads them: `headline` (the title), `first_benefit` (the line that goes first) and `deck` (the box in front).
  You can also use them in a campaign, for example to show another paywall when `first_benefit` is `looks`.
- After a purchase the app goes on with what the person wanted: the new deck opens, or the style is set. That still works, because `DashboardPaywall` sets `entitled` and `ProSheet` waits for it.
- If you add a locked starter deck, its box is not in the pictures. The page then shows `hero.png`, and the title still names the deck.

**Check:** the app builds, and after the onboarding your Superwall paywall shows, with your three prices. Tap a locked starter deck: its name is in the title and its box lies in front.

## 3. Supabase: your database

Recallo keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Promises to change first

The app tells people that their data stays on the phone. From the first row you send, that is not true any more. Change these words **in the same version** that connects Supabase,
together with your privacy policy and App Store Connect › App Privacy. Or leave that data out of Supabase, and keep the promise.

| File | What it says now | True with Supabase |
|---|---|---|
| `WelcomeStep.swift` | "… It works offline and needs no account." | "… It works offline and needs no sign-up." |
| `PrivacyStep.swift` | "No account, no email, no password" | "No sign-up, no email, no password" |
| `PrivacyStep.swift` | "Cards and progress stay on this iPhone" | "Cards and progress are on this iPhone, with a private copy online" |
| `HelpCenterView.swift` | "Only on this iPhone. There is no account and nothing is uploaded. Export a deck as CSV from its menu to keep a copy." | "On this iPhone, with a private copy online that only your app can open. Export a deck as CSV from its menu to keep a copy of your own." |
| `SettingsView.swift` | "Your decks, cards and progress are stored only on this iPhone. \(AppConfig.name) has no accounts and no servers." | "Your decks, cards and progress are stored on this iPhone, with a private copy online." |
| `SettingsView.swift` | "Every deck, folder, card and review on this iPhone will be removed. You cannot get them back." | "Every deck, folder, card and review will be removed, here and online. You cannot get them back." |

The new sentences are true only when you have done what they say. The paywall makes no promise about where the data is, so its text can stay. "Voices run on your phone" in `DeckSettingsView.swift` stays true.

**Cards are private too.** People write anything on a card, also names, and add their own pictures. The rules keep other users out, but the owner of the project can read every row: look at them as little as you can.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The onboarding answers and the settings | `user_id` | `AppModel` | `OnboardingFlow.install()`, and when a setting changes: `SettingsView.swift`, `DailyGoalSheet.swift`, `StudyView.toggleTyping()` and `StudyView.finish()` | with the user |
| `folders` | A group of decks | `id` | `Folder` | `FolderFormSheet.save()` and `ArrangeSheet.moveFolders()` | `FolderView.deleteFolder()` |
| `decks` | One box and its settings | `id` | `Deck` | new: `OnboardingFlow.install()`, `DeckFormSheet.save()`, `HomeView.importFile()`, `LibraryDeckPreview.add()`, `DeckSettingsView.duplicate()`. Changed: see below | `DeckConfirmations.swift` and `DeckDetailView.deleteDeck()` |
| `cards` | One card and when it comes back | `id` | `Card` | with its new deck; `AddCardsView.save()`, `EditCardView.swift`, `MoveCardSheet.swift`, `StudyView.freeze()`; after studying, `StudyView.complete()` | `StudyView.deletePending()` and `DeckDetailView.swift`, in two places |
| `review_logs` | One answer. The streak and the calendar count them | `id` | `ReviewLog` | `StudyView.complete()` | with the user |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**How the tables hang together**

- `decks.folder_id` points to a folder, and `cards.deck_id` to a deck. So save in this order: folder, deck, card. A card is refused while its deck is not there, also when you send things again at the next start.
- Deleting works as in the app. Delete a folder: its decks stay and move to Home. Delete a deck: its cards go too. You only delete the one row.
- `review_logs` keeps the answers of a deleted card, as the app does, or the streak would break. That is why `card_id` is not a link there.
- Both links go together with `user_id`. So nobody can put a card in another person's deck.

**Good to know**

- **A deck changes in many places:** `DeckFormSheet.swift` (name and cover), `MoveDeckSheet.swift`, `ArrangeSheet.moveDecks()`, `AlgorithmList.swift`, archiving in `DeckConfirmations.swift`, `DeckDetailView.archiveDeck()` and `ArchiveView.restore()`,
  and every switch in `DeckSettingsView.swift` (send the deck once, when that page closes). Send `deck.row` with the key `id`.
- **Many cards change at once** in "Reset progress" and "Import cards" of `DeckSettingsView.swift`. `Backend.save` takes a list too: `deck.cards.compactMap(\.row)` is one request.
- **Studying sends two requests for a whole session**, not two for each answer. An answer that was undone is never sent. If iOS closes the app in the middle of a session, its answers are on the phone and not in Supabase:
  send the answers of the last day again at the next start.
- **Send every new deck.** The change below sends the decks of the onboarding only. Until you also send the decks that are made later, their cards are refused, and with them all cards of a mixed study session, because one request
  is all or nothing. The app does not show this. Look in `cards` after studying a new deck.
- **Photos:** `Card.frontPhoto` and `Card.backPhoto` go to the private bucket `photos`, named `<card id>-front.jpg` and `<card id>-back.jpg`. The row keeps that name. After `AddCardsView` and `EditCardView`, upload `card.photos` too.
  When a deck is deleted, call `Backend.deletePhotos` for the photos of its cards first: the database cannot remove files.
- `ReviewLog` is the only model without an id. The change below adds `remoteID`. The others have one.
- How many cards are due, the learning status and the streak are worked out from these rows. Do not store them.
- `AppModel.entitled` is about paying: Superwall knows it. `AppModel.paywallSeen` stays on the phone.

### The code

**New file `Sources/Services/Backend.swift`**

```swift
import Foundation
import Supabase

/// The only file that talks to Supabase. Without a project in the settings `client` is nil and the app stays on the phone.
enum Backend {
    static let client: SupabaseClient? = {
        // Stored without "https://", because an xcconfig reads "//" as a comment.
        guard let host = info("SupabaseHost"), let key = info("SupabaseKey"), let url = URL(string: "https://\(host)") else { return nil }
        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()

    /// The signed-in user, made without a form the first time. iOS keeps the session in the keychain.
    static func userID() async throws -> UUID? {
        guard let client else { return nil }
        if let user = client.auth.currentUser { return user.id }
        // Two calls at the same moment share one sign-in, so a person never gets two users.
        if let signingIn { return try await signingIn.value }
        let task = Task { try await client.auth.signInAnonymously().user.id }
        signingIn = task
        defer { signingIn = nil }
        return try await task.value
    }

    private static var signingIn: Task<UUID, any Error>?

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "id".
    static func save(_ row: some Encodable & Sendable, in table: String, key: String) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).upsert(row, onConflict: key).execute()
    }

    static func delete(from table: String, matching values: [String: String]) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// Returns the path to save in the row.
    static func uploadPhoto(_ jpeg: Data, named name: String) async throws -> String? {
        guard let client, let user = try await userID() else { return nil }
        let path = "\(user.uuidString.lowercased())/\(name).jpg"
        try await client.storage.from("photos").upload(path, data: jpeg, options: FileOptions(contentType: "image/jpeg", upsert: true))
        return path
    }

    static func deletePhotos(named names: [String]) async throws {
        guard let client, !names.isEmpty, let user = try await userID() else { return }
        try await client.storage.from("photos").remove(paths: names.map { "\(user.uuidString.lowercased())/\($0).jpg" })
    }

    /// "Delete all data": the pictures first, then the user and with it every row.
    static func deleteAccount() async throws {
        guard let client, let user = client.auth.currentUser else { return }
        let folder = user.id.uuidString.lowercased()
        while true {
            let files = try await client.storage.from("photos").list(path: folder)
            guard !files.isEmpty else { break }
            try await client.storage.from("photos").remove(paths: files.map { "\(folder)/\($0.name)" })
        }
        try await client.rpc("delete_my_account").execute()
        try await client.auth.signOut(scope: .local)
    }

    private static func info(_ key: String) -> String? {
        let value = (Bundle.main.object(forInfoDictionaryKey: key) as? String)?.trimmingCharacters(in: .whitespaces)
        return value?.isEmpty == false ? value : nil
    }
}
```

**New file `Sources/Services/Rows.swift`**

```swift
import Foundation
import SwiftData

/// What goes to Supabase: one struct per table, with the column names of `setup/supabase.sql`.
/// The user id is left out on purpose: the database fills it in from the signed-in user.
nonisolated struct ProfileRow: Encodable, Sendable {
    let goal, language, level: String?
    let daily_goal: Int
    let types_answers, reminders_on, haptics_on: Bool
    let reminder_minutes: Int
    let appearance: String
    let last_celebration: String?
    let sessions_completed: Int
}

nonisolated struct DeckRow: Encodable, Sendable {
    let id: UUID
    let folder_id: OrNull<UUID>
    let name, emoji: String
    let cover_id: OrNull<String>
    let library_id: String?
    let created_at: Date
    let sort_index: Int
    let is_archived: Bool
    let algorithm: String
    let shuffle: Bool
    let front_language, back_language: String
    let speak_whole_card, autoplay: Bool
    let style, font: String
    let text_size: Double
    let centered: Bool
}

/// Named "record" because `CardRow` is a line in the deck page.
nonisolated struct CardRecord: Encodable, Sendable {
    let id, deck_id: UUID
    let front, back, front_photo, back_photo: String
    let created_at: Date
    let is_frozen: Bool
    let ease, interval_days: Double
    let reps, lapses: Int
    let due: OrNull<Date>
    let last_reviewed: OrNull<Date>
    let last_grade: OrNull<Int>
}

nonisolated struct ReviewLogRow: Encodable, Sendable {
    let id: UUID
    let date: Date
    let grade: Int
    let card_id, deck_id: UUID
}

/// Sends `null` for an empty value. Swift leaves it out, and then the old value would stay in the database:
/// a deck that left its folder, or a card that starts again.
nonisolated struct OrNull<Value: Encodable & Sendable>: Encodable, Sendable {
    let value: Value?

    init(_ value: Value?) { self.value = value }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}

extension Backend {
    /// Call it when the onboarding ends, and again when a setting changes.
    static func saveProfile(_ model: AppModel) {
        let row = ProfileRow(
            goal: model.answer(OnboardingConfig.goalID), language: model.answer(OnboardingConfig.languageID),
            level: model.answer(OnboardingConfig.levelID), daily_goal: model.dailyGoal, types_answers: model.typesAnswers,
            reminders_on: model.remindersOn, haptics_on: model.hapticsOn, reminder_minutes: model.reminderMinutes,
            appearance: model.appearance.rawValue, last_celebration: model.lastCelebration.map(dayText),
            sessions_completed: model.sessionsCompleted
        )
        Task { try? await save(row, in: "profiles", key: "user_id") }
    }

    /// The day as it is on this phone. A moment in time would be another day for a person far from London.
    private static func dayText(_ date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }
}

extension Deck {
    var row: DeckRow {
        DeckRow(id: id, folder_id: OrNull(folder?.id), name: name, emoji: emoji, cover_id: OrNull(coverID), library_id: libraryID,
                created_at: createdAt, sort_index: sortIndex, is_archived: isArchived, algorithm: algorithmRaw, shuffle: shuffle,
                front_language: frontLanguage, back_language: backLanguage, speak_whole_card: speakWholeCard, autoplay: autoplay,
                style: styleRaw, font: fontRaw, text_size: textSize, centered: centered)
    }

    /// For a new deck. The deck goes first, because every card points to it. All cards go in one request.
    func sendWithCards() {
        let (deck, rows, photos) = (row, cards.compactMap(\.row), cards.flatMap(\.photos))
        Task {
            do {
                try await Backend.save(deck, in: "decks", key: "id")
                if !rows.isEmpty { try await Backend.save(rows, in: "cards", key: "id") }
                for photo in photos { _ = try await Backend.uploadPhoto(photo.jpeg, named: photo.name) }
            } catch {
                // The phone has everything. Send it again at the next start.
            }
        }
    }
}

extension Card {
    /// Nil while the card is in no deck.
    var row: CardRecord? {
        guard let deck else { return nil }
        return CardRecord(id: id, deck_id: deck.id, front: front, back: back,
                       front_photo: frontPhoto == nil ? "" : "\(photoName("front")).jpg",
                       back_photo: backPhoto == nil ? "" : "\(photoName("back")).jpg",
                       created_at: createdAt, is_frozen: isFrozen, ease: ease, interval_days: intervalDays, reps: reps,
                       lapses: lapses, due: OrNull(due), last_reviewed: OrNull(lastReviewed),
                       last_grade: OrNull(lastGradeRaw))
    }

    var photos: [(name: String, jpeg: Data)] {
        [("front", frontPhoto), ("back", backPhoto)].compactMap { side, data in data.map { (photoName(side), $0) } }
    }

    private func photoName(_ side: String) -> String { "\(id.uuidString.lowercased())-\(side)" }

    /// Removes it from Supabase, with its pictures. Call it before the card is deleted on the phone.
    func remove() {
        let (id, photos) = (id.uuidString.lowercased(), photos.map(\.name))
        Task {
            try? await Backend.deletePhotos(named: photos)
            try? await Backend.delete(from: "cards", matching: ["id": id])
        }
    }
}

extension StudySession {
    /// Sends the answers of this session, and its cards with their new dates, in two requests. An answer that was
    /// undone is already gone from the phone, so it is not sent.
    func send(in context: ModelContext) {
        let start = startedAt
        let logs = (try? context.fetch(FetchDescriptor<ReviewLog>(predicate: #Predicate { $0.date >= start }))) ?? []
        let answers = logs.map { ReviewLogRow(id: $0.remoteID, date: $0.date, grade: $0.gradeRaw, card_id: $0.cardID, deck_id: $0.deckID) }
        let cards = seen.compactMap(\.row)
        Task {
            if !answers.isEmpty { try? await Backend.save(answers, in: "review_logs", key: "id") }
            if !cards.isEmpty { try? await Backend.save(cards, in: "cards", key: "id") }
        }
    }
}
```

The profile, the decks, the cards and the answers are ready. Write `folders` in the same way, from the table above.

**Change `Sources/Data/ReviewLog.swift`**

```diff
--- a/Sources/Data/ReviewLog.swift
+++ b/Sources/Data/ReviewLog.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class ReviewLog {
+    /// The id of this answer in Supabase.
+    var remoteID = UUID()
     var date: Date
     var gradeRaw: Int
```

**Change `Sources/Features/Study/StudySession.swift`**

```diff
--- a/Sources/Features/Study/StudySession.swift
+++ b/Sources/Features/Study/StudySession.swift
@@ -8,4 +8,5 @@ import SwiftData
 @Observable
 final class StudySession {
+    let startedAt = Date.now
     private(set) var queue: [Card]
     private(set) var total: Int
```

**Change `Sources/Features/Study/StudyView.swift`**

```diff
--- a/Sources/Features/Study/StudyView.swift
+++ b/Sources/Features/Study/StudyView.swift
@@ -229,4 +229,5 @@ struct StudyView: View {
         doomed = nil
         takeOff(card)
+        card.remove()
         context.delete(card)
         toast = ToastMessage(text: "Card deleted", symbol: "trash")
@@ -258,4 +259,6 @@ struct StudyView: View {
         // A message would lie on the buttons of the finish page.
         toast = nil
+        session.send(in: context)
+        Analytics.track("study_finished", ["answers": session.answered, "missed_cards": session.missed.count])
         model.sessionsCompleted += 1
         if model.sessionsCompleted == 3 { model.asksForReview = true }
```

**Change `Sources/Features/Onboarding/OnboardingFlow.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingFlow.swift
+++ b/Sources/Features/Onboarding/OnboardingFlow.swift
@@ -108,4 +127,6 @@ final class OnboardingFlow {
         model.typesAnswers = habits[OnboardingConfig.typesAnswers] ?? false
         try? context.save()
+        Backend.saveProfile(model)
+        for deck in decks { deck.sendWithCards() }
     }
 }
```

The profile and the first decks are sent at the end of the onboarding. `StudyView` also sends the event `study_finished`; step 4 lists them all.

**The rules for saving**

- The phone comes first. Save on the phone as today, then send the same row. If sending fails, the app goes on; send it again at the next start.
- Use `Backend.save` with the table's key. It adds the row or replaces the old one, so sending twice does no harm.
- Tables with an `id` need an id that never changes. Give the model `var remoteID = UUID()` **before your first release**, and send it as `id`.
- Swift leaves out an empty optional. When a person clears a value, send `null` for it, or the old value stays in the database.
- Who has paid is never a column. Ask Superwall: a copy is wrong after the first refund.
- An anonymous user lives on one phone. To bring the data to a new phone, add [Sign in with Apple](https://supabase.com/docs/guides/auth/social-login/auth-apple) and link it
  to that user. Then read the tables once, when the app on the new phone is empty.
- An app with accounts must let people delete them. `Backend.deleteAccount()` does it. Call it from the app's own "delete everything" button.
- Tell people in your privacy policy, and in App Store Connect › App Privacy, what you now keep.

In this app that button is "Delete all data" in Settings (`SettingsView.deleteEverything()`). Call `Backend.deleteAccount()` there, **before** the phone is emptied. If it fails, say so and offer another try: nobody may think that their cards are gone when they are not.
On the phone this button keeps the settings. In Supabase everything goes, the profile too. The next thing that the person saves makes a new user.

**Check:** finish the onboarding with one box and the example card (it has a picture). `profiles` has one row, `decks` has two, `cards` has 21, and the picture is in the bucket. Study a few cards to the end: `review_logs` has one row for each answer, and those cards have a date in `due`.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 13 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`, and each question also sends `question_answered`. Steps 3 and 4 show only to people who picked a new language in step 2, so their numbers are missing for the others.

| Step | `step_id` | What it asks | Answer that is sent | Saved as |
|---|---|---|---|---|
| 1 | `welcome` | "Learn it once. Keep it.", start page | | |
| 2 | `goal` | "What do you want to remember?" | `languages`, `exam`, `other` | `profiles.goal` |
| 3 | `language` | "Which language?" | `spanish`, `french`, `german`, `italian`, `hiragana`, `portuguese` | `profiles.language` |
| 4 | `level` | "How well do you know it?" | `new`, `some` | `profiles.level` |
| 5 | `pace` | "How many cards a day?" | `5`, `10`, `20`, `30`, `50` | `profiles.daily_goal` |
| 6 | `firstCard` | "Write a card": a word, its meaning, and a picture if they like. The question is `first_card` | `given` | a row in `decks` and one in `cards` |
| 7 | `boxes` | "Take a box or two" | the ids of the starter decks, for example `flags,spanish`, or `none` | rows in `decks` and `cards` |
| 8 | `habits` | "Is this you?": three cards, so three answers, `hears`, `surprise` and `types` | `yes`, `no` | `decks.speak_whole_card`, `decks.shuffle`, `profiles.types_answers` |
| 9 | `curve` | How the gaps grow, no question | | |
| 10 | `science` | "Known since 1885", no question | | |
| 11 | `privacy` | "Your cards are yours", no question | | |
| 12 | `reminder` | "A nudge on days with cards", then the iOS question. It can be skipped | sends `reminder_set` | `profiles.reminders_on`, `profiles.reminder_minutes` |
| 13 | `packing` | "Packing your things", then the app opens | | |

After the last step comes the paywall. A person who goes back and answers again sends the answer again: the last one counts.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `RecalloApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingFlow.move()`, and step 1 in `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | A question is done | `OnboardingFlow.trackAnswers()` | `step`, `question`, `answer` |
| `reminder_set` | The iOS question about notifications is answered | `OnboardingFooter.ask()`, and `SettingsView.swift` | `on`, `hour` |
| `onboarding_completed` | The last step ends | `PackingStep.pack()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts, or Lifetime is bought | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `study_finished` | A study session ends. **The main action of this app** | `StudyView.complete()` | `answers`, `missed_cards` |
| `premium_asked` | Something locked is tapped. Shows what people want to pay for | `Router.askForPro` | `reason`: `overview`, `decks`, `folders`, `deck`, `algorithm`, `card_look`, `autoplay` |
| `deck_added` | A new deck is there | `DeckFormSheet.save()`, `LibraryDeckPreview.add()`, `HomeView.importFile()`, `DeckSettingsView.duplicate()` | `source`: `own`, `library`, `import`, `copy`; `library_id` for a starter deck |
| `card_added` | "Add" on the page for new cards | `AddCardsView.save()` | `has_photo`, `reverse` |

**Never send to Mixpanel:** what is on a card, a picture, the name of an own deck or folder, or the name of an imported file. People write private things there. The question `first_card` sends only `given`. The ids of starter decks are ours, so they can go.

**Superwall gets nothing about the person.** It gets the three values of step 2. They come from the app's own words: a title, a benefit, the id of a starter deck. Never put the name of an own deck in them.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/RecalloApp.swift`**

```diff
--- a/Sources/RecalloApp.swift
+++ b/Sources/RecalloApp.swift
@@ -17,4 +17,8 @@ struct RecalloApp: App {
                 .environment(speaker)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [Deck.self, Folder.self, Card.self, ReviewLog.self])
```

**Change `Sources/Features/Onboarding/OnboardingStep.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingStep.swift
+++ b/Sources/Features/Onboarding/OnboardingStep.swift
@@ -1,7 +1,10 @@
 import Foundation
 
-enum OnboardingStep: Hashable {
+enum OnboardingStep: String, CaseIterable {
     case welcome, goal, language, level, pace, firstCard, boxes, habits, curve, science, privacy, reminder, packing
 
+    /// The same number for everyone, also when the language questions are left out.
+    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }
+
     /// The order for one goal. The language questions only appear for "Learn a language".
     static func flow(goal: String?) -> [OnboardingStep] {
```

**Change `Sources/Features/Onboarding/OnboardingFlow.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingFlow.swift
+++ b/Sources/Features/Onboarding/OnboardingFlow.swift
@@ -52,4 +52,6 @@ final class OnboardingFlow {
         isForward = offset > 0
         let target = steps[index + offset]
+        if isForward { trackAnswers() }
+        Analytics.track("onboarding_step_viewed", ["step": target.number, "step_id": target.rawValue])
         isLeavingWelcome = step == .welcome || target == .welcome
         Task {
@@ -59,4 +61,21 @@ final class OnboardingFlow {
     }
 
+    /// The answers of the page that is left. What a person writes on the first card is never sent.
+    private func trackAnswers() {
+        let answers: [(question: String, answer: String?)] = switch step {
+        case .goal: [(OnboardingConfig.goalID, model.answer(OnboardingConfig.goalID))]
+        case .language: [(OnboardingConfig.languageID, model.answer(OnboardingConfig.languageID))]
+        case .level: [(OnboardingConfig.levelID, model.answer(OnboardingConfig.levelID))]
+        case .pace: [("pace", String(model.dailyGoal))]
+        case .firstCard: [("first_card", "given")]
+        case .boxes: [("boxes", pickedDecks.isEmpty ? "none" : pickedDecks.sorted().joined(separator: ","))]
+        case .habits: OnboardingConfig.habits.map { ($0.id, habits[$0.id] == true ? "yes" : "no") }
+        default: []
+        }
+        for (question, answer) in answers {
+            Analytics.track("question_answered", ["step": step.number, "question": question, "answer": answer ?? ""])
+        }
+    }
+
     /// Free decks, and the deck of the language they chose.
     var offeredDecks: [StarterDeck] { StarterDecks.all.filter { !model.isLocked($0) } }
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -14,5 +14,10 @@ struct OnboardingView: View {
             if let flow { OnboardingStack(flow: flow) }
         }
-        .onAppear { if flow == nil { flow = OnboardingFlow(model: model) } }
+        .onAppear {
+            guard flow == nil else { return }
+            flow = OnboardingFlow(model: model)
+            Analytics.track("onboarding_started")
+            Analytics.track("onboarding_step_viewed", ["step": OnboardingStep.welcome.number, "step_id": OnboardingStep.welcome.rawValue])
+        }
     }
 }
```

**Change `Sources/Features/Onboarding/OnboardingFooter.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingFooter.swift
+++ b/Sources/Features/Onboarding/OnboardingFooter.swift
@@ -59,4 +59,5 @@ struct OnboardingFooter: View {
         Task {
             model.remindersOn = await Reminders.requestPermission()
+            Analytics.track("reminder_set", ["on": model.remindersOn, "hour": model.reminderMinutes / 60])
             isAsking = false
             flow.next()
```

**Change `Sources/Features/Onboarding/PackingStep.swift`**

```diff
--- a/Sources/Features/Onboarding/PackingStep.swift
+++ b/Sources/Features/Onboarding/PackingStep.swift
@@ -66,4 +66,5 @@ struct PackingStep: View {
         withAnimation(Motion.reduced(Motion.band, reduceMotion: reduceMotion)) { isBanded = true }
         try? await Task.sleep(for: Motion.beforeOpening)
+        Analytics.track("onboarding_completed")
         model.onboardingDone = true
     }
```

**To see these numbers in Benji App OS**, connect [Mixpanel](https://os.benji.app/docs/keys-mixpanel) and [Superwall](https://os.benji.app/docs/keys-superwall) there. On the Mixpanel card, under **Event names**, fill in:

| Field | Value |
|---|---|
| Install event | `onboarding_started` |
| Sign-up event | `onboarding_completed` |
| Paywall view event | `paywall_viewed` |
| Trial start event | `trial_started` |
| Purchase event | `purchase_completed` |
| Active user event | `app_opened` |

**The first three reports to make:** the steps of `onboarding_step_viewed` by `step_id` (where people stop); `onboarding_started` → `onboarding_completed` → `paywall_viewed` →
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `study_finished`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView` show `DashboardPaywall` every time. Then delete `CustomPaywall.swift`, `PaywallHero.swift` and `PlanTile.swift`, and take `defaultPlan` and `coverIDs` out of `PaywallConfig`. Keep `PlansUnavailable.swift`, `plans`, `headline(for:)` and `benefits(for:)`: the new page uses them. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
