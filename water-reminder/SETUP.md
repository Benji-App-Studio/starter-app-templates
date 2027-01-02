# Make Sipwell yours: accounts, database, events and paywall

Sipwell runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Sipwell -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $9.99 | `$rc_annual` |
| Lifetime | `pro_lifetime` | non-consumable | for ever | none | $24.99 | `$rc_lifetime` |

The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which. The free trial is an introductory offer of the type *Free* on the yearly product. The lifetime product is not a
subscription: make it under *In-App Purchases*, not in the subscription group.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the price page is drawn by `PlansView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app. Free without paying: water, green tea, coffee and juice, all days, reminders, four friends and three letters a day.
Locked: 16 drinks, the other friends, the challenges, own drinks and all letters.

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
| `onboarding_complete` | After the onboarding | `PlansView.swift`, when `AppModel.stage` is the paywall |
| `locked_content` | Something locked, and "See the plans" on Me | `PlansView.swift`, after `Navigator.askPrice` |

The app sends three words with each placement: `title` and `message` name the thing that was tapped, and `reason` is its id (`PaywallReason` in `AppSheet.swift`). The paywall's headline follows them. You can also
use `reason` in an audience of the campaign, for example to show another paywall to people who tap `challenges`.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = 4CC3F0
 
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
   Sipwell:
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
/// The paywall itself is `DashboardPaywall`; Superwall buys from inside it, so there are no plans to load here.
final class SuperwallPurchaseService: PurchaseService {
    private var onChange: (Bool) -> Void = { _ in }
    /// "Remind me two days before" on the paywall.
    private var remindsBeforeEnd = true

    var supportsDashboardPaywall: Bool { true }

    /// Superwall is configured here, before the first screen, because `Superwall.shared` stops the app without it.
    init(apiKey: String) {
        Superwall.configure(apiKey: apiKey)
        Superwall.shared.delegate = self
        Superwall.shared.setUserAttributes(["trial_reminder": true])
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

    /// The box on the paywall. It can send its value as true or as text.
    func userAttributesDidChange(newAttributes: [String: Any]) {
        guard let value = newAttributes["trial_reminder"] else { return }
        remindsBeforeEnd = "\(value)" == "true" || "\(value)" == "1"
    }

    func handleSuperwallEvent(withInfo eventInfo: SuperwallEventInfo) {
        switch eventInfo.event {
        case .paywallOpen(let paywall):
            Analytics.track("paywall_viewed", ["placement": paywall.presentedByPlacementWithName ?? "", "paywall_name": paywall.name])
        case .paywallDecline(let paywall):
            Analytics.track("paywall_dismissed", ["placement": paywall.presentedByPlacementWithName ?? ""])
        case .freeTrialStart(let product, _):
            Analytics.track("trial_started", ["plan": product.productIdentifier])
            remind(trialDays: product.trialPeriodDays)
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

    /// Keeps the promise of the box: two days before the first payment, as a notification of the app itself.
    private func remind(trialDays: Int) {
        guard remindsBeforeEnd, trialDays > 2, let end = Calendar.current.date(byAdding: .day, value: trialDays, to: .now) else { return }
        Task { await Reminders.scheduleTrialEnd(end) }
    }
}
```

The next file replaces the one that is there.

**New file `Sources/Features/Plans/DashboardPaywall.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard. It closes from its X, after a purchase or a restore, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    /// Kept as it was when the page opened: a purchase changes the stage while the page is still there.
    @State private var placement: String
    let reason: PaywallReason
    let onClose: () -> Void

    @State private var attempt = 0

    init(placement: String, reason: PaywallReason, onClose: @escaping () -> Void) {
        _placement = State(initialValue: placement)
        self.reason = reason
        self.onClose = onClose
    }

    /// What the page needs to name the thing that was tapped.
    private var params: [String: Any] {
        ["title": reason.title, "message": reason.text, "reason": reason.rawValue]
    }

    var body: some View {
        ZStack {
            Theme.air
            ProgressView()
            SuperwallKit.PaywallView(
                placement: placement,
                params: params,
                onRequestDismiss: { _, _ in onClose() },
                onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                onErrorView: { _ in failed }
            )
            .id(attempt)
        }
        .ignoresSafeArea()
    }

    /// Nobody is held here: the free app is one tap away.
    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The prices could not load")
                .font(Theme.Typeface.title)
            Text("Check your connection, then try again.")
                .foregroundStyle(Theme.secondary)
            MainButton(title: "Try again", ground: .card) { attempt += 1 }
            QuietButton(title: "Not now", color: Theme.accent, action: onClose)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.air)
    }
}
```

**Change `Sources/Features/Plans/PlansView.swift`**

```diff
--- a/Sources/Features/Plans/PlansView.swift
+++ b/Sources/Features/Plans/PlansView.swift
@@ -2,5 +2,5 @@ import SwiftUI
 
 /// The plans, under the surface of the same water: what Pro adds, two prices, and the day of the first payment.
-/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the page from the RevenueCat dashboard is shown.
+/// With a Superwall key the paywall from the Superwall dashboard is shown instead.
 struct PlansView: View {
     let reason: PaywallReason
@@ -8,8 +8,9 @@ struct PlansView: View {
     let onClose: () -> Void
     @Environment(PurchaseStore.self) private var store
+    @Environment(AppModel.self) private var model
 
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
+            DashboardPaywall(placement: model.stage == .paywall ? "onboarding_complete" : "locked_content", reason: reason, onClose: onClose)
         } else {
             WaterPlans(reason: reason, layout: layout, onClose: onClose)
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
@@ -2,11 +2,5 @@ import SwiftUI
 
 /// Paywall copy and plans. Prices here are only for the mock purchase; real prices come from the store.
-///
-/// RevenueCat setup: entitlement `pro`; in the default offering, `$rc_lifetime` (non-consumable),
-/// `$rc_annual` (yearly, with a 7-day free trial as its introductory offer).
 enum PaywallConfig {
-    /// `.custom` shows the built-in paywall even with a RevenueCat key; `.revenueCat` shows the one
-    /// designed in the RevenueCat dashboard when a key is set.
-    static let style: PaywallStyle = .custom
     static let plans: [PlanConfig] = [
         PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime access", mockPrice: 24.99),
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- **The reminder stays a promise of the app.** "Remind me two days before" sets the user attribute `trial_reminder` on the paywall, and the app plans its own notification when the trial starts. Do not also switch on a trial notification in Superwall, or people get two.
- In the practice paywall the person's own friend floats on the water, and the water moves. The Superwall page cannot do that, so it shows a picture with the otter.
- The water of the app still rises before the paywall opens and after it closes. Nothing to do for that.

**Check:** the app builds, and after the onboarding your Superwall paywall shows with "Fill it with more". Close it, open Friends and tap a challenge, then "Start with Pro": now it says "Ten days, one friend".

## 3. Supabase: your database

Sipwell keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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

| File | What it says now |
|---|---|
| `MeView.swift` | "Your days, friends, challenges and your own drinks are removed from this phone." The change below says the truth again. |

The onboarding and the paywall make no promise about where the data is, so their text can stay.

### Private by nature

**The answers can say that a person is pregnant or breastfeeding, and they hold the weight. A drink can be alcohol. An own goal can come from a doctor.** Many laws protect this kind of data more than other data. Before you send it:

- Ask first. Show one clear page, "Keep a copy of my days?", with Yes and No. With No, return at the start of `Backend.later`: everything the app sends goes through it.
- In App Store Connect › App Privacy, add *Health* to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.
- You can also keep the answers on the phone: leave `sex`, `weight_kg` and `custom_goal_ml` out of `ProfileRow`, and take the call of `DayGoal.send` out of `DrinkLog.pour()`. All of them, because the goal alone gives the weight or a pregnancy away.
  The app works the same.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers of the onboarding and the settings. **Sensitive** | `user_id` | `AppModel` and `HydrationSettings` | `RootView.swift`, when one of them changes | with the user |
| `drinks` | One drink that was poured. **Sensitive** when it is alcohol | `id` | `Drink` | `DrinkLog.pour()` and `DrinkLog.update()` | `DrinkLog.remove()`, also for Undo |
| `day_goals` | The goal that applied on a day. **Sensitive**: it comes from the weight and from who drinks | `user_id,day` | `DayGoal` | `DrinkLog.pour()` | with the user |
| `beverages` | A drink of the list that the person made or changed | `user_id,id` | `Beverage` | `DrinkEditor.save()`, `MyDrinksView.toggle()` and `MyDrinksView.move()` | `DrinkEditor.delete()` |
| `rewards` | Friends, the challenge, the letters. **Sensitive**: a challenge can be about alcohol | `user_id` | `Rewards` | `RootView.swift`, when one of them changes | with the user |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **`Drink` had no id.** The change below gives it `remoteID`. Do it before your first release: in an app that people already have, all old drinks would get the same id.
- `day` is a day, not a moment. `Drink.day` already has the right text, in the person's own time zone. Never work it out again from `logged_at`.
- Amounts are always in millilitres and weights in kilograms, also for a person who counts in ounces and pounds.
- The full glasses, the days in a row and the averages are not saved. The app counts them from the days.
- "Log a glass" in a reminder runs while the app is closed. `Backend.settled()` keeps the app awake until that drink is sent.
- `AppModel.entitled` and `AppModel.paywallSeen` are about paying: Superwall knows them.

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

    /// False before the first row, and again after "Delete all data".
    static var hasUser: Bool { client?.auth.currentUser != nil }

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,day".
    static func save(_ row: some Encodable & Sendable, in table: String, key: String) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).upsert(row, onConflict: key).execute()
    }

    static func delete(from table: String, matching values: [String: String]) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// Does the work after all earlier work, one after the other. A drink that is poured
    /// and taken back at once then never stays behind in the database.
    static func later(_ work: @escaping () async throws -> Void) {
        guard client != nil else { return }
        let earlier = last
        last = Task {
            await earlier?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

    /// Waits until everything is sent. iOS stops the app soon after "Log a glass" in a reminder.
    static func settled() async { await last?.value }

    /// "Delete all data": the user, and with it every row. Waits for rows that are still on their way.
    static func deleteAccount() async throws {
        await settled()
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
nonisolated struct ProfileRow: Encodable, Equatable, Sendable {
    let sex: String?
    let weight_kg: Int?
    let activity, weather: String?
    let custom_goal_ml: Int?
    let volume_unit, weight_unit, appearance: String
    let reminders_enabled, smart_reminders: Bool
    let reminder_start_minute, reminder_end_minute, reminder_interval: Int
    let reminder_days: [Int]
    let moving_water, haptics: Bool

    /// Writes an empty answer as null. Left out, the old value would stay in the database.
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(sex, forKey: .sex)
        try c.encode(weight_kg, forKey: .weight_kg)
        try c.encode(activity, forKey: .activity)
        try c.encode(weather, forKey: .weather)
        try c.encode(custom_goal_ml, forKey: .custom_goal_ml)
        try c.encode(volume_unit, forKey: .volume_unit)
        try c.encode(weight_unit, forKey: .weight_unit)
        try c.encode(appearance, forKey: .appearance)
        try c.encode(reminders_enabled, forKey: .reminders_enabled)
        try c.encode(smart_reminders, forKey: .smart_reminders)
        try c.encode(reminder_start_minute, forKey: .reminder_start_minute)
        try c.encode(reminder_end_minute, forKey: .reminder_end_minute)
        try c.encode(reminder_interval, forKey: .reminder_interval)
        try c.encode(reminder_days, forKey: .reminder_days)
        try c.encode(moving_water, forKey: .moving_water)
        try c.encode(haptics, forKey: .haptics)
    }

    private enum CodingKeys: CodingKey {
        case sex, weight_kg, activity, weather, custom_goal_ml, volume_unit, weight_unit, appearance, reminders_enabled, smart_reminders
        case reminder_start_minute, reminder_end_minute, reminder_interval, reminder_days, moving_water, haptics
    }

    @MainActor init(model: AppModel, settings: HydrationSettings) {
        let answers = model.goalAnswers
        sex = answers.sex?.rawValue
        weight_kg = answers.weightKg
        activity = answers.activity?.rawValue
        weather = answers.weather?.rawValue
        custom_goal_ml = settings.customGoalMl
        volume_unit = settings.unit.rawValue
        weight_unit = settings.weightUnit.rawValue
        appearance = model.appearance.rawValue
        reminders_enabled = settings.remindersEnabled
        smart_reminders = settings.smartReminders
        reminder_start_minute = settings.reminderStart
        reminder_end_minute = settings.reminderEnd
        reminder_interval = settings.reminderInterval
        reminder_days = settings.reminderDays.sorted()
        moving_water = settings.animations
        haptics = settings.haptics
    }
}

nonisolated struct RewardsRow: Encodable, Equatable, Sendable {
    let friends: [String]
    let active_friend: String
    let last_friend_day, challenge, challenge_start: String?
    let finished_challenges, read_letters: [String]

    /// Only the first friend, and nothing else yet.
    var isNew: Bool { friends.count == 1 && challenge == nil && finished_challenges.isEmpty && read_letters.isEmpty }

    /// Writes an empty value as null, so a challenge that was stopped also stops in the database.
    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(friends, forKey: .friends)
        try c.encode(active_friend, forKey: .active_friend)
        try c.encode(last_friend_day, forKey: .last_friend_day)
        try c.encode(challenge, forKey: .challenge)
        try c.encode(challenge_start, forKey: .challenge_start)
        try c.encode(finished_challenges, forKey: .finished_challenges)
        try c.encode(read_letters, forKey: .read_letters)
    }

    private enum CodingKeys: CodingKey {
        case friends, active_friend, last_friend_day, challenge, challenge_start, finished_challenges, read_letters
    }

    @MainActor init(_ rewards: Rewards) {
        friends = rewards.collected
        active_friend = rewards.activeCritterID
        last_friend_day = rewards.lastCollectDay
        challenge = rewards.challengeID
        challenge_start = rewards.challengeStart
        finished_challenges = rewards.finishedChallenges
        read_letters = rewards.readTips
    }
}

nonisolated struct DrinkRow: Encodable, Sendable {
    let id: UUID
    let day: String
    let amount_ml: Int
    let logged_at: Date
    let beverage_id, name: String
    let color: Int
    let cup: String
    let hydration, caffeine_mg: Int
    let sugary, alcohol: Bool
}

nonisolated struct DayGoalRow: Encodable, Sendable {
    let day: String
    let goal_ml: Int
}

nonisolated struct BeverageRow: Encodable, Sendable {
    let id, name: String
    let size_ml, hydration, caffeine_mg: Int
    let sugary, alcohol: Bool
    let cup: String
    let color: Int
    let on_today: Bool
    let sort_order: Int
    let is_free, is_custom: Bool
}

extension Drink {
    /// Sends the drink to Supabase. Call it after the drink is saved on the phone.
    @MainActor func send() {
        let row = DrinkRow(id: remoteID, day: day, amount_ml: amountMl, logged_at: loggedAt, beverage_id: beverageID, name: name, color: colorHex,
                           cup: cupRaw, hydration: hydration, caffeine_mg: caffeineMg, sugary: sugary, alcohol: alcohol)
        Backend.later { try await Backend.save(row, in: "drinks", key: "id") }
    }
}

extension DayGoal {
    /// The goal that applied on a day. It is sent with every drink of that day.
    @MainActor static func send(_ goalMl: Int, on day: String) {
        let row = DayGoalRow(day: day, goal_ml: goalMl)
        Backend.later { try await Backend.save(row, in: "day_goals", key: "user_id,day") }
    }
}

extension Beverage {
    /// Sends a drink of the list that was made or changed. Drinks nobody touched are the same in every copy of the app.
    @MainActor func send() {
        let row = BeverageRow(id: id, name: name, size_ml: sizeMl, hydration: hydration, caffeine_mg: caffeineMg, sugary: sugary, alcohol: alcohol,
                              cup: cupRaw, color: colorHex, on_today: enabled, sort_order: order, is_free: free, is_custom: isCustom)
        Backend.later { try await Backend.save(row, in: "beverages", key: "user_id,id") }
    }

    /// Call it after the drink with this id is deleted on the phone.
    @MainActor static func remove(_ id: String) {
        Backend.later { try await Backend.delete(from: "beverages", matching: ["id": id]) }
    }
}
```

**Change `Sources/Data/Drink.swift`**

```diff
--- a/Sources/Data/Drink.swift
+++ b/Sources/Data/Drink.swift
@@ -7,4 +7,6 @@ import SwiftData
 @Model
 final class Drink {
+    /// The id of the row in Supabase. It never changes.
+    var remoteID: UUID = UUID()
     var day: String
     var amountMl: Int
```

**Change `Sources/Features/Hydration/DrinkLog.swift`**

```diff
--- a/Sources/Features/Hydration/DrinkLog.swift
+++ b/Sources/Features/Hydration/DrinkLog.swift
@@ -16,5 +16,9 @@ final class DrinkLog {
         context.insert(drink)
         Self.record(goalMl: goalMl, on: day, context: context)
-        return save(context, failure: Failures.pour) ? drink : nil
+        guard save(context, failure: Failures.pour) else { return nil }
+        drink.send()
+        DayGoal.send(goalMl, on: day)
+        Analytics.track("drink_logged", ["today": day == DayKey.key()])
+        return drink
     }
 
@@ -24,10 +28,12 @@ final class DrinkLog {
         drink.amountMl = amountMl
         drink.loggedAt = loggedAt
-        _ = save(context, failure: Failures.edit)
+        if save(context, failure: Failures.edit) { drink.send() }
     }
 
     func remove(_ drink: Drink, context: ModelContext) {
+        let id = drink.remoteID.uuidString.lowercased()
         context.delete(drink)
-        _ = save(context, failure: Failures.remove)
+        guard save(context, failure: Failures.remove) else { return }
+        Backend.later { try await Backend.delete(from: "drinks", matching: ["id": id]) }
     }
```

**Change `Sources/Features/MyDrinks/DrinkEditor.swift`**

```diff
--- a/Sources/Features/MyDrinks/DrinkEditor.swift
+++ b/Sources/Features/MyDrinks/DrinkEditor.swift
@@ -151,19 +151,22 @@ struct DrinkEditor: View {
         drink.sugary = sugary
         drink.alcohol = alcohol
-        finish()
+        if finish() { drink.send() }
     }
 
     private func delete(_ beverage: Beverage) {
+        let id = beverage.id
         context.delete(beverage)
-        finish()
+        if finish() { Beverage.remove(id) }
     }
 
-    private func finish() {
+    private func finish() -> Bool {
         do {
             try context.save()
             dismiss()
+            return true
         } catch {
             context.rollback()
             failed = Notice(title: "That was not saved", message: "Your phone could not save it, usually because storage is full. Try again.")
+            return false
         }
     }
```

**Change `Sources/Features/MyDrinks/MyDrinksView.swift`**

```diff
--- a/Sources/Features/MyDrinks/MyDrinksView.swift
+++ b/Sources/Features/MyDrinks/MyDrinksView.swift
@@ -107,4 +107,5 @@ struct MyDrinksView: View {
         withAnimation(Motion.quick) { beverage.enabled.toggle() }
         try? context.save()
+        beverage.send()
     }
 
@@ -114,4 +115,5 @@ struct MyDrinksView: View {
         for (index, beverage) in (list + others).enumerated() { beverage.order = index }
         try? context.save()
+        list.forEach { $0.send() }
     }
 }
```

**Change `Sources/RootView.swift`**

```diff
--- a/Sources/RootView.swift
+++ b/Sources/RootView.swift
@@ -61,4 +61,25 @@ struct RootView: View {
         .onChange(of: settings.animations) { updateMotion() }
         .onChange(of: scenePhase) { if scenePhase == .active { clock.look() } }
+        .onChange(of: ProfileRow(model: model, settings: settings)) { _, row in
+            guard model.onboardingDone else { return }
+            Backend.later { try await Backend.save(row, in: "profiles", key: "user_id") }
+        }
+        .onChange(of: RewardsRow(rewards)) { _, row in
+            // "Delete all data" empties the friends after the user is gone. That must not make a new user.
+            guard model.onboardingDone, Backend.hasUser || !row.isNew else { return }
+            Backend.later { try await Backend.save(row, in: "rewards", key: "user_id") }
+        }
+        .onChange(of: model.onboardingDone) {
+            // The answers were given before this moment, so they are sent once here.
+            guard model.onboardingDone else { return }
+            let profile = ProfileRow(model: model, settings: settings), friends = RewardsRow(rewards)
+            Backend.later {
+                try await Backend.save(profile, in: "profiles", key: "user_id")
+                try await Backend.save(friends, in: "rewards", key: "user_id")
+            }
+        }
+        .onChange(of: book.isMet(clock.today, today: clock.today)) { _, isFull in
+            if isFull { Analytics.track("glass_full", ["days_in_a_row": book.streak(today: clock.today)]) }
+        }
         .task { await clock.run() }
         .task(id: reminderKey(book)) {
```

**Change `Sources/Features/Me/MeView.swift`**

```diff
--- a/Sources/Features/Me/MeView.swift
+++ b/Sources/Features/Me/MeView.swift
@@ -59,7 +59,7 @@ struct MeView: View {
                 row("trash.fill", "Delete all data", note: "Drinks, friends and challenges", color: Theme.danger) { asksDelete = true }
                     .confirmationDialog("Delete all data?", isPresented: $asksDelete, titleVisibility: .visible) {
-                        Button("Delete all data", role: .destructive, action: deleteAll)
+                        Button("Delete all data", role: .destructive, action: deleteEverywhere)
                     } message: {
-                        Text("Your days, friends, challenges and your own drinks are removed from this phone. Your goal and reminders stay.")
+                        Text("Your days, friends, challenges and your own drinks are removed from this phone and from our server. Your goal and reminders stay on this phone.")
                     }
             }
@@ -153,4 +153,16 @@ struct MeView: View {
     }
 
+    /// The copy in the database goes first. If that fails nothing is gone yet, and the person is told.
+    private func deleteEverywhere() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                deleteAll()
+            } catch {
+                notice = Notice(title: "Nothing is deleted yet", message: "Your copy on our server could not be reached. Check your connection and try again.")
+            }
+        }
+    }
+
     private func deleteAll() {
         guard log.deleteAll(context: context) else { return }
```

`DrinkLog` and `RootView` also send an event here; step 4 lists them all.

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

In this app that button is "Delete all data" in `MeView.swift`, and the change above does it: first the database, then the phone. If the database cannot be reached, nothing is deleted and the app says so.
The goal and the settings stay on the phone. The next drink makes a new user, and the next change of a setting its new row in `profiles`.

**Check:** finish the onboarding and pour your first glass. `profiles`, `rewards`, `drinks` and `day_goals` each have one row. Pour a second one and tap Undo: its row comes and goes.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 11 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | "Your phone is the glass", start page | | |
| 2 | `units` | "How do you count?" | `ml`, `oz` | `volume_unit`, `weight_unit` |
| 3 | `who` | "Who drinks from this glass?" | only `given` | `sex` |
| 4 | `weight` | "What do you weigh?" | only `given` | `weight_kg` |
| 5 | `movement` | "How much do you move?" | `low`, `medium`, `high` | `activity` |
| 6 | `weather` | "What is it like outside?" | `hot`, `warm`, `temperate`, `cold` | `weather` |
| 7 | `doctor` | "Did a doctor tell you how much to drink?" | only `given` | |
| 8 | `hours` | "When does your day start and end?" | only `given` | `reminder_start_minute`, `reminder_end_minute` |
| 9 | `plan` | "Your glass", the goal and its sum | | `custom_goal_ml`, when the person sets the number |
| 10 | `firstDrink` | "Pour your first glass" | sends `drink_logged` | the drink is a row in `drinks` |
| 11 | `reminders` | "A word when you forget", then the iOS question | sends `reminder_set` | `reminders_enabled` |

After step 11 comes the paywall. A person who leaves in the middle goes on at the same step, so a step can be seen twice.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `SipwellApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | An answer, or Next under a question | `OnboardingView.answered()` | `step`, `question`, `answer` |
| `reminder_set` | The last page is answered with "Turn on reminders", and when reminders are turned on or off later | `OnboardingView.swift`, `RemindersView.swift` | `on` |
| `onboarding_completed` | The last step ends | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts, or the lifetime product is bought | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `drink_logged` | A drink is poured and saved. **The main action of this app** | `DrinkLog.pour()` | `today` (false for an earlier day) |
| `reminder_used` | "Log a glass" in a reminder; `drink_logged` comes with it | `ReminderAnswer.swift` | |
| `glass_full` | Today's goal is reached. It can come again after Undo | `RootView.swift` | `days_in_a_row` |
| `friend_arrived` | A friend comes for a full glass | `Rewards.swift` | `number` |
| `challenge_started` | A ten-day challenge starts | `Rewards.swift` | none, on purpose |
| `challenge_finished` | Its ten days are done and the friend is let in | `Rewards.swift` | none, on purpose |
| `letter_read` | A letter is opened for the first time | `Rewards.swift` | `letter` |

**Never send to Mixpanel:** who drinks, the weight, the goal, the answer about the doctor, which drink it was, and which challenge. The goal alone can give the weight or a pregnancy away, and a challenge
or a drink can tell that somebody drinks alcohol.

**Superwall gets no word about the person.** Only the title, the lines and the id of what was tapped, and whether they want the reminder before the trial ends.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/SipwellApp.swift`**

```diff
--- a/Sources/SipwellApp.swift
+++ b/Sources/SipwellApp.swift
@@ -34,4 +34,8 @@ struct SipwellApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(container)
```

**Change `Sources/Features/Onboarding/OnboardingStep.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingStep.swift
+++ b/Sources/Features/Onboarding/OnboardingStep.swift
@@ -5,4 +5,7 @@ enum OnboardingStep: Int, CaseIterable {
     case welcome, units, who, weight, movement, weather, doctor, hours, plan, firstDrink, reminders
 
+    /// The name of the page in Mixpanel. Never change it: the reports go by it.
+    var analyticsID: String { String(describing: self) }
+
     /// Where the page is kept, so a start that was broken off goes on at the same place.
     static let key = "onboarding.step"
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -64,5 +64,5 @@ struct OnboardingView: View {
         }
         .onAppear(perform: start)
-        .onChange(of: step) { _, _ in arrive() }
+        .onChange(of: step) { _, _ in arrive(); trackStep() }
         .onChange(of: place) { stand() }
         .onChange(of: today.hydrationMl) { stand() }
@@ -293,4 +293,6 @@ struct OnboardingView: View {
         water.hasBottle = false
         stand()
+        if step == .welcome { Analytics.track("onboarding_started") }
+        trackStep()
         Task {
             try? await Task.sleep(for: water.isMoving ? .milliseconds(450) : .zero)
@@ -311,4 +313,5 @@ struct OnboardingView: View {
         guard !isGoingOn else { return }
         isGoingOn = true
+        trackAnswer()
         model.goalAnswers = answers
         water.pour(BeverageCatalog.waterColor, share: 0.04)
@@ -320,4 +323,22 @@ struct OnboardingView: View {
     }
 
+    private func trackStep() {
+        // finish() clears the kept page, and the first one must not be sent again.
+        guard !model.onboardingDone else { return }
+        Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": step.analyticsID])
+    }
+
+    /// The units, the movement and the weather are sent. Who drinks, the weight and the doctor are about a person's health: only
+    /// that they were answered.
+    private func trackAnswer() {
+        let answer: String = switch step {
+        case .units: settings.unit.rawValue
+        case .movement: answers.activity?.rawValue ?? ""
+        case .weather: answers.weather?.rawValue ?? ""
+        default: "given"
+        }
+        Analytics.track("question_answered", ["step": step.rawValue + 1, "question": step.analyticsID, "answer": answer])
+    }
+
     private func move(_ by: Int) {
         guard let next = OnboardingStep(rawValue: step.rawValue + by) else { return }
@@ -333,4 +354,5 @@ struct OnboardingView: View {
         Task {
             settings.remindersEnabled = await Reminders.requestPermission()
+            Analytics.track("reminder_set", ["on": settings.remindersEnabled])
             isAsking = false
             finish()
@@ -340,4 +362,5 @@ struct OnboardingView: View {
     private func finish() {
         desk.forget()
+        Analytics.track("onboarding_completed")
         Task {
             if !model.entitled { await water.flood() }
```

**Change `Sources/Features/Me/RemindersView.swift`**

```diff
--- a/Sources/Features/Me/RemindersView.swift
+++ b/Sources/Features/Me/RemindersView.swift
@@ -59,5 +59,7 @@ struct RemindersView: View {
         .tint(Theme.accent)
         .task(id: scenePhase) { access = await Reminders.access() }
-        .onChange(of: settings.remindersEnabled) { _, isOn in if isOn { ask() } }
+        .onChange(of: settings.remindersEnabled) { _, isOn in
+            if isOn { ask() } else { Analytics.track("reminder_set", ["on": false]) }
+        }
         .haptic(.selection, trigger: settings.reminderDays, enabled: settings.haptics)
         .alert(ReminderConfig.deniedTitle, isPresented: $isDenied) {
@@ -110,4 +112,5 @@ struct RemindersView: View {
             }
             access = await Reminders.access()
+            if settings.remindersEnabled { Analytics.track("reminder_set", ["on": true]) }
         }
     }
```

**Change `Sources/Features/Hydration/ReminderAnswer.swift`**

```diff
--- a/Sources/Features/Hydration/ReminderAnswer.swift
+++ b/Sources/Features/Hydration/ReminderAnswer.swift
@@ -22,4 +22,5 @@ final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
         BeverageLibrary.seedIfNeeded(context: context)
         guard let water = BeverageLibrary.water(context: context) else { return }
+        Analytics.track("reminder_used")
         let goal = settings.goalMl(answers: model.answers)
         DrinkLog().pour(water.sizeMl, of: water, goalMl: goal, context: context)
@@ -27,4 +28,5 @@ final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
         let drinks = (try? context.fetch(FetchDescriptor<Drink>(predicate: #Predicate { $0.day == today }))) ?? []
         await Reminders.sync(settings.reminderState, lastDrink: .now, isFullToday: DayIntake(drinks: drinks, goalMl: goal).isComplete)
+        await Backend.settled()
     }
```

**Change `Sources/State/Rewards.swift`**

```diff
--- a/Sources/State/Rewards.swift
+++ b/Sources/State/Rewards.swift
@@ -59,4 +59,5 @@ final class Rewards {
         lastCollectDay = today
         activeCritterID = critter.id
+        Analytics.track("friend_arrived", ["number": dailyCollectedCount])
         return critter
     }
@@ -69,4 +70,5 @@ final class Rewards {
         challengeID = challenge.id
         challengeStart = today
+        Analytics.track("challenge_started")
     }
 
@@ -80,4 +82,5 @@ final class Rewards {
         if !collected.contains(challenge.critterID) { collected.append(challenge.critterID) }
         if !finishedChallenges.contains(challenge.id) { finishedChallenges.append(challenge.id) }
+        Analytics.track("challenge_finished")
         challengeID = nil
         challengeStart = nil
@@ -91,5 +94,7 @@ final class Rewards {
 
     func markRead(_ tip: Tip) {
-        if !readTips.contains(tip.id) { readTips.append(tip.id) }
+        guard !readTips.contains(tip.id) else { return }
+        readTips.append(tip.id)
+        Analytics.track("letter_read", ["letter": tip.id])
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `drink_logged`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `WaterPlans` and `PlansWords` from `PlansView.swift` and `SoftEdges` from `Card.swift`, and let `PlansView` show `DashboardPaywall` every time. Keep `PaywallConfig.swift`: Me shows its `features`, so change them together with the words of your paywall. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
