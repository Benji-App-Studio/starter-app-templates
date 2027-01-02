# Make Deepflow yours: accounts, database, events and paywall

Deepflow runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Deepflow -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Monthly | `pro_monthly` | subscription | 1 month | none | $1.99 | `$rc_monthly` |
| Yearly | `pro_yearly` | subscription | 1 year | none | $14.99 | `$rc_annual` |
| Forever | `pro_lifetime` | non-consumable | for ever | none | $29.99 | `$rc_lifetime` |

Put the first two in one subscription group. Forever is not a subscription: make it under **In-App Purchases**, as a *non-consumable*, outside the group.
The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** all three say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the plans are a card drawn by `PaywallCard.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step that page comes from your
Superwall account and looks the same. It stays a **soft** paywall: it never opens by itself at the start, and the X goes back to the free app.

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
| `room_plans` | In the room: the plus on the pie pill, and GET PRO on the cards "not enough pies", "Bake more with Pro" (once per launch, in a break) and "Pro needed" (strict focus) | `RoomView.swift` |
| `shop_plans` | In the shop: the Pro banner, the plus on the pie pill, and GET PRO on the card "not enough pies" | `ShopView.swift` |

What is free and what is Pro is in the app, not in Superwall (`Economy.swift`): free bakes 1 cookie per focused minute. Pro bakes 3, and 1 pie per 10 minutes. Pies buy the best furniture and looks.
Strict focus is for Pro only. There is no limit on the number of sessions.

Two things are different from the practice card. The sky is behind the plans instead of the room, because a Superwall page cannot show the screen under it.
And after a purchase the page goes away and the app's own thank-you card comes in.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = E9796A
 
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
   Deepflow:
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
       - target: DeepflowWidgets
     info:
@@ -31,5 +39,8 @@ targets:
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

First the file that sends events. The code of steps 2 and 3 already uses it. It sends nothing until you paste your Mixpanel token in step 4. Not using Mixpanel? Leave this file out, and every line with `Analytics.` too.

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
/// The paywall itself is `SuperwallPlans`; Superwall buys from inside it, so there are no plans to load here.
final class SuperwallPurchaseService: PurchaseService {
    private var onChange: (Bool) -> Void = { _ in }

    /// Superwall is configured here, before the first screen, because `Superwall.shared` stops the app without it.
    init(apiKey: String) {
        Superwall.configure(apiKey: apiKey)
        Superwall.shared.delegate = self
    }

    /// The plans page comes from the Superwall dashboard.
    var supportsDashboardPaywall: Bool { true }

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

**New file `Sources/Features/Paywall/SuperwallPlans.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The plans from the Superwall dashboard, over the whole screen. The page draws the same board as `CardShell` on the
/// app's sky. Closing it goes back to the room or the shop. Without a connection it says so and offers another try.
struct SuperwallPlans: View {
    let placement: String
    let onClose: () -> Void
    @State private var attempt = 0

    var body: some View {
        PaywallView(
            placement: placement,
            // After a purchase the page stays until `PaywallCard` swaps it for the thank-you.
            onRequestDismiss: { _, result in if case .declined = result { onClose() } },
            onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
            onErrorView: { _ in failed }
        )
        .id(attempt)
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                LinearGradient(colors: [Theme.skyTop, Theme.skyBottom], startPoint: .top, endPoint: .bottom)
                Theme.scrim
                ProgressView().tint(Theme.onColor)
            }
            // Larger than the screen, so no edge shows while the page drops in like a card.
            .padding(-Theme.Size.toastTop)
            .ignoresSafeArea()
        }
    }

    private var failed: some View {
        CardShell(title: PaywallConfig.title) {
            Text("THE PLANS DIDN'T LOAD. CHECK YOUR CONNECTION.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Button("TRY AGAIN") { attempt += 1 }
                .buttonStyle(.compact(.coral))
            Button("NOT NOW", action: onClose)
                .buttonStyle(.compact(.cream))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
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
+        service.supportsDashboardPaywall && PaywallConfig.style == .superwall
     }
```

**Change `Sources/Config/PaywallStyle.swift`**

```diff
--- a/Sources/Config/PaywallStyle.swift
+++ b/Sources/Config/PaywallStyle.swift
@@ -2,6 +2,6 @@ import Foundation
 
 enum PaywallStyle {
-    /// The paywall designed in the RevenueCat dashboard (needs a key).
-    case revenueCat
+    /// The paywall designed in the Superwall dashboard (needs a key).
+    case superwall
     /// The paywall in `Features/Paywall` (works with or without a key).
     case custom
```

**Change `Sources/Config/PaywallConfig.swift`**

```diff
--- a/Sources/Config/PaywallConfig.swift
+++ b/Sources/Config/PaywallConfig.swift
@@ -5,5 +5,5 @@ import Foundation
 enum PaywallConfig {
     /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
+    static let style: PaywallStyle = .superwall
     static let title = "\(AppConfig.name.uppercased()) PRO"
     static let benefits: [ProBenefit] = [
```

**Change `Sources/Features/Paywall/PaywallCard.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallCard.swift
+++ b/Sources/Features/Paywall/PaywallCard.swift
@@ -8,4 +8,7 @@ struct PaywallCard: View {
     @Environment(AppModel.self) private var model
     @Environment(\.openURL) private var openURL
+    @Environment(\.accessibilityReduceMotion) private var reduceMotion
+    /// The Superwall placement of the screen that opens the plans.
+    let placement: String
     let onClose: () -> Void
     @State private var selected = PaywallConfig.defaultPlan
@@ -15,4 +18,18 @@ struct PaywallCard: View {
 
     var body: some View {
+        ZStack {
+            // Once the person has Pro, the card below takes over with the pet's thank-you.
+            if store.showsDashboardPaywall && !model.entitled {
+                SuperwallPlans(placement: placement, onClose: onClose)
+                    .transition(.opacity)
+            } else {
+                card
+                    .transition(Motion.cardTransition(reduceMotion: reduceMotion))
+            }
+        }
+        .animation(Motion.card, value: model.entitled)
+    }
+
+    private var card: some View {
         CardShell(title: PaywallConfig.title, onClose: onClose) {
             if model.entitled {
```

**Change `Sources/Features/Room/RoomView.swift`**

```diff
--- a/Sources/Features/Room/RoomView.swift
+++ b/Sources/Features/Room/RoomView.swift
@@ -308,5 +308,5 @@ struct RoomView: View {
             EditPetCard(onShop: { open(.shop) }, onClose: close)
         case .paywall:
-            PaywallCard(onClose: close)
+            PaywallCard(placement: "room_plans", onClose: close)
         case .upsell:
             UpsellCard(onPro: { show(.paywall) }, onClose: close)
```

**Change `Sources/Features/Shop/ShopView.swift`**

```diff
--- a/Sources/Features/Shop/ShopView.swift
+++ b/Sources/Features/Shop/ShopView.swift
@@ -116,5 +116,5 @@ struct ShopView: View {
             NotEnoughCard(ware: ware, onFocus: focus, onPro: { self.card = .paywall }, onClose: { self.card = nil })
         case .paywall:
-            PaywallCard { self.card = nil }
+            PaywallCard(placement: "shop_plans") { self.card = nil }
         }
     }
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. The plus on the pie pill opens your Superwall paywall, and the X goes back to the room. After a test purchase the pet says thank you.

## 3. Supabase: your database

Deepflow keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Promises to change first

Deepflow does not tell people that their data stays on the phone, so there are no words to change in the app or on the paywall. Your privacy policy and App Store Connect › App Privacy must still say what you now keep.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The pet, the wallet, what is owned, and the settings | `user_id` | `RoomState`, kept by `RoomStore` | `StoryView.advance()`, `FocusTimer.finish()`, and when something is bought (`RoomStore.buy()`) or a setting changes | with the user |
| `placed_items` | A piece of furniture in its spot | `user_id,place,slot` | `RoomState.rooms` | `RoomStore.put()` | `RoomStore.clear()` |
| `focus_sessions` | A finished focus session | `user_id,started_at` | `FocusSession` | `FocusTimer.finish()`, and `BookView.retag()` when its tag changes | with the user |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **Tags are the person's own words.** `tags` and `tag` can say anything, such as a client's name. They are in the database so that they come back on a new phone. Never send them to Mixpanel.
- `RoomStore` saves on the phone at every change, also while someone drags the volume. Do not send a row from there. Send the profile when Settings or a card closes.
- Breaks, cancelled sessions and burnt batches are not saved on the phone, so they have no rows either. Mixpanel counts them.
- The app stores no photos.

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,started_at".
    static func save(_ row: some Encodable & Sendable, in table: String, key: String) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).upsert(row, onConflict: key).execute()
    }

    static func delete(from table: String, matching values: [String: String]) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// "Delete all data": the user, and with it every row.
    static func deleteAccount() async throws {
        guard let client, client.auth.currentUser != nil else { return }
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

/// What goes to Supabase: one struct per table, with the column names of `setup/supabase.sql`.
/// The user id is left out on purpose: the database fills it in from the signed-in user.
nonisolated struct ProfileRow: Encodable, Sendable {
    let pet_name: String
    /// Only sent when the story ends. Nil leaves the column as it is.
    let onboarding_done_at: Date?
    let cookies, pies: Int
    let owned_items, owned_places, owned_skins: [String]
    let place, skin: String
    let gifted, sounds: Bool
    let ambience: String
    let ambience_volume: Double
    let strict, keep_baking, screen_always_on, alerts: Bool
    let focus_minutes, break_minutes: Int
    let tags: [String]
    let tag: String
}

extension RoomStore {
    /// The pet, the wallet and the settings. Save it when the story ends, after each batch, and when something is bought or a setting changes.
    func profileRow(storyDoneAt: Date? = nil) -> ProfileRow {
        ProfileRow(
            pet_name: state.petName, onboarding_done_at: storyDoneAt, cookies: state.cookies, pies: state.pies,
            owned_items: state.ownedItems.sorted(), owned_places: state.ownedPlaces.map(\.rawValue).sorted(), owned_skins: state.ownedSkins.sorted(),
            place: state.place.rawValue, skin: state.skin, gifted: state.gifted, sounds: state.sounds,
            ambience: state.ambience.rawValue, ambience_volume: state.ambienceVolume,
            strict: state.strict, keep_baking: state.keepBaking, screen_always_on: state.screenAlwaysOn, alerts: state.alerts,
            focus_minutes: state.focusMinutes, break_minutes: state.breakMinutes, tags: state.tags, tag: state.tag ?? ""
        )
    }
}

nonisolated struct FocusSessionRow: Encodable, Sendable {
    let started_at, ended_at: Date
    let minutes, cookies, pies: Int
    let tag: String
}

extension FocusSession {
    var row: FocusSessionRow {
        FocusSessionRow(started_at: startedAt, ended_at: endedAt, minutes: minutes, cookies: cookies, pies: pies, tag: tag)
    }
}
```

These two rows are ready. Write `placed_items` in the same way, from the table above.

**Change `Sources/Features/Focus/Engine/FocusTimer.swift`**

```diff
--- a/Sources/Features/Focus/Engine/FocusTimer.swift
+++ b/Sources/Features/Focus/Engine/FocusTimer.swift
@@ -58,4 +58,5 @@ final class FocusTimer {
 
     func startFocus(minutes: Int, tag: String?) async {
+        Analytics.track("focus_session_started", ["minutes": minutes, "tag": TagConfig.eventName(tag)])
         await begin(.focus, minutes: minutes, tag: tag)
     }
@@ -187,9 +188,18 @@ final class FocusTimer {
         let reward = Economy.reward(minutes: minutes, pro: model.entitled)
         room.earn(reward)
-        context.insert(FocusSession(
+        let baked = FocusSession(
             minutes: minutes, startedAt: session.startedAt, endedAt: end,
             cookies: reward.cookies, pies: reward.pies, tag: session.tag ?? ""
-        ))
+        )
+        context.insert(baked)
         try? context.save()
+        Analytics.track("focus_session_completed", ["minutes": minutes, "tag": TagConfig.eventName(session.tag)])
+        let row = baked.row
+        let profile = room.profileRow()
+        Task {
+            try? await Backend.save(row, in: "focus_sessions", key: "user_id,started_at")
+            // The wallet grew with this batch.
+            try? await Backend.save(profile, in: "profiles", key: "user_id")
+        }
         state = .finished(minutes: minutes, reward: reward)
     }
```

This change also sends the two focus events of step 4.

The events use this name for the tag:

**Change `Sources/Config/TagConfig.swift`**

```diff
--- a/Sources/Config/TagConfig.swift
+++ b/Sources/Config/TagConfig.swift
@@ -8,3 +8,9 @@ enum TagConfig {
     /// How a session without a tag is listed in the book.
     static let none = "NO TAG"
+
+    /// The tag for Mixpanel. A tag in the person's own words is only "custom".
+    static func eventName(_ tag: String?) -> String {
+        guard let tag, !tag.isEmpty else { return "none" }
+        return starters.contains(tag) ? tag.lowercased() : "custom"
+    }
 }
```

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

In this app that button is "DELETE ALL DATA" in Settings (`SettingsCard.deleteAll()`).

**Check:** finish the story and one focus session. `profiles` and `focus_sessions` each have a row. To test without waiting, turn on FAST OVEN in Settings: it is there in builds from Xcode, and a minute takes a second.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

The onboarding is a story, not a quiz: a welcome card and then the 9 beats of `StoryConfig.beats`. That makes 10 steps, and each one sends `onboarding_step_viewed`.
There are two questions, and they also send `question_answered`. Going back sends the step again.

| Step | `step_id` | What it shows or asks | Answers | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | Start card. Over it iOS asks once if it may send alerts | `alerts`: `allowed`, `not_allowed` | `alerts` |
| 2 | `beat_1` | "Oh! You spotted me" | | |
| 3 | `beat_2` | "What's my name?" The person types a name for the pet, or keeps PIP | `name`: never sent, only `given` | `pet_name` |
| 4 | `beat_3` | The pet fell off a star | | |
| 5 | `beat_4` | The bakery | | |
| 6 | `beat_5` | The phone makes the pet forget the oven | | |
| 7 | `beat_6` | The batch burns | | |
| 8 | `beat_7` | Hold the button to bake the first cookie | | |
| 9 | `beat_8` | The first cookie | | |
| 10 | `beat_9` | The room, "Let's focus!" | | `onboarding_done_at` |

After step 10 the room opens, with a present. There is no paywall in the story.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `DeepflowApp.swift` | |
| `onboarding_started` | The welcome card shows for the first time | `StoryView.swift` | |
| `onboarding_step_viewed` | A step shows | `StoryView.swift` | `step`, `step_id` |
| `question_answered` | iOS has asked about alerts | `StoryView.askForAlerts()` | `step`, `question` = `alerts`, `answer` |
| `question_answered` | The pet has a name | `StoryView.advance()` | `step`, `question` = `name`, `answer` = `given` |
| `onboarding_completed` | "Let's focus!" on the last step | `StoryView.advance()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts. No plan has one today: it is ready for the day you add one | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A plan is bought, also Forever | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `focus_session_started` | The focus timer starts | `FocusTimer.startFocus()` | `minutes`, `tag` |
| `focus_session_completed` | A batch is done. **The main action of this app** | `FocusTimer.finish()` | `minutes`, `tag` |
| `focus_session_burnt` | A focus session is stopped early, or strict focus ends it | `FocusTimer.stop()`, only when `phase` is `focus` | `minutes`, `strict` |
| `break_started` | A break starts | `FocusTimer.startBreak()` | `minutes` |
| `item_bought` | Something new is paid with cookies or pies | `RoomStore.buy()`, only when it was not owned | `item_id`, `currency` |
| `upsell_viewed` | The card "Bake more with Pro" shows in a break | `RoomView.timerMoved()` | |
| `strict_focus_blocked` | Someone without Pro turns on strict focus | `TimerSetupPanel.toggleStrict()`, and the switch in `SettingsCard.swift` | |
| `alerts_turned_on` | The ding is switched on in Settings and iOS allows it | `SettingsCard.confirmAlerts()` | |

`tag` is one of the five tags that the app starts with (`work`, `study`, `reading`, `creative`, `chores`), else `custom` or `none`. `TagConfig.eventName()` does that.

**Never send to Mixpanel:** the pet's name, or a tag in the person's own words. Superwall gets neither: this paywall needs no word from the person, so the app sets no user attribute.

### The code

`Analytics.swift` is in the app since step 2.

**Change `Sources/DeepflowApp.swift`**

```diff
--- a/Sources/DeepflowApp.swift
+++ b/Sources/DeepflowApp.swift
@@ -36,4 +36,8 @@ struct DeepflowApp: App {
                 .environment(timer)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(container)
```

**Change `Sources/Features/Story/StoryView.swift`**

```diff
--- a/Sources/Features/Story/StoryView.swift
+++ b/Sources/Features/Story/StoryView.swift
@@ -57,7 +57,13 @@ struct StoryView: View {
         .task { await askForAlerts() }
         .onAppear { name = room.petName }
+        .onChange(of: index, initial: true) { old, now in
+            if old == now { Analytics.track("onboarding_started") }
+            Analytics.track("onboarding_step_viewed", ["step": stepNumber, "step_id": beat.map { "beat_\($0.id)" } ?? "welcome"])
+        }
     }
 
     private var beat: StoryBeat? { index.map { StoryConfig.beats[$0] } }
+    /// The welcome card is step 1, so the first beat is step 2.
+    private var stepNumber: Int { (index ?? -1) + 2 }
 
     @ViewBuilder
@@ -90,8 +96,13 @@ struct StoryView: View {
             name = room.petName
             nameFocused = false
+            // The name itself is the person's own word, so it is never sent.
+            Analytics.track("question_answered", ["step": stepNumber, "question": "name", "answer": "given"])
         }
         let next = index.map { $0 + 1 } ?? 0
         guard next < StoryConfig.beats.count else {
+            Analytics.track("onboarding_completed")
             model.storyDone = true
+            let profile = room.profileRow(storyDoneAt: .now)
+            Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
             return
         }
@@ -120,4 +131,5 @@ struct StoryView: View {
             try? await Task.sleep(for: .milliseconds(600))
             room.state.alerts = await SessionAlerts.requestPermission() == .granted
+            Analytics.track("question_answered", ["step": 1, "question": "alerts", "answer": room.state.alerts ? "allowed" : "not_allowed"])
         case .denied, .needsSettings:
             break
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `focus_session_completed`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, take out of `PaywallCard.swift` everything that belongs to the practice plans (the benefits, the tiles, CONTINUE, the links), and keep the thank-you that shows when `model.entitled` is true. Then delete `PlanTile.swift`, and the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only the practice plans used. Keep `BenefitRow.swift` and `PaywallConfig.benefits`: `UpsellCard.swift` shows them too.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
