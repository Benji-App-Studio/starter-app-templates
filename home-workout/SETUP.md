# Make Rally yours: accounts, database, events and paywall

Rally runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Rally -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $39.99 | `$rc_annual` |
| Weekly | `pro_weekly` | subscription | 1 week | none | $4.99 | `$rc_weekly` |

Put both in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the paywall is drawn by `PaywallView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step the page comes from your
Superwall account and looks the same, with its sheet "See all plans". It stays a **soft** paywall: the X opens the app with the free workout, Classic Seven.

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
| `onboarding_plan` | In the onboarding, after the reminder question and before the name | `RootView.swift` |
| `locked_content` | A locked workout or plan, more than one round, a second workout of your own, the card on Today, and "See Rally Pro" in Settings | `RootView.swift`, from `AppModel.requestPro()` |

What is free and what is Pro is in the app, not in Superwall: free has Classic Seven with one round and one workout of your own (`OwnWorkout.freeLimit`). Pro has the four-week plans, all workouts, more rounds, and no limit on your own workouts.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = F23B35
 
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
   Rally:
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
/// The paywall itself is `DashboardPaywall`; Superwall buys from inside it, so there are no plans to load here.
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

**New file `Sources/Features/Paywall/DashboardPaywall.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard. It is soft: it closes from the X, after a purchase, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    let placement: String
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ProgressView()
            if isReady {
                SuperwallKit.PaywallView(
                    placement: placement,
                    onRequestDismiss: { _, _ in onClose() },
                    onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            // The headline reads {{ user.plan_title }}, and the picture follows {{ user.partner }}. Nothing else is sent.
            Superwall.shared.setUserAttributes(["plan_title": model.goal.plan.title, "partner": model.partner.rawValue])
            isReady = true
        }
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PlansUnavailable { attempt += 1 }
            SecondaryButton(title: "Not now", action: onClose)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
```

This file is already in the app. Replace all of it.

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -31,5 +31,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -42,19 +42,14 @@ protocol PurchaseService: AnyObject {
     /// The entitlement after restoring.
     func restore() async throws -> Bool
-    /// True when the paywall designed in the RevenueCat dashboard can be shown.
+    /// True when the paywall designed in the Superwall dashboard can be shown.
     var supportsDashboardPaywall: Bool { get }
 }
 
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

**Change `Sources/Config/PaywallConfig.swift`**

```diff
--- a/Sources/Config/PaywallConfig.swift
+++ b/Sources/Config/PaywallConfig.swift
@@ -25,6 +25,6 @@ struct Benefit: Identifiable {
 
 enum PaywallStyle {
-    /// The paywall designed in the RevenueCat dashboard (needs a key).
-    case revenueCat
+    /// The paywall designed in the Superwall dashboard (needs a key).
+    case superwall
     /// The paywall in `Features/Paywall` (works with or without a key).
     case custom
@@ -33,5 +33,5 @@ enum PaywallStyle {
 enum PaywallConfig {
     /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
+    static let style: PaywallStyle = .superwall
     /// `{plan}` is the plan picked from the goal, e.g. "Burn Plan".
     static let headline = "Your {plan} is ready"
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -2,7 +2,8 @@ import SwiftUI
 
 /// The soft paywall, step 9 of onboarding and the screen behind every locked item. The X closes it
-/// and the app opens on the free Classic Seven. With a RevenueCat key and
-/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
+/// and the app opens on the free Classic Seven. With a Superwall key and
+/// `PaywallConfig.style == .superwall`, the dashboard paywall is shown instead.
 struct PaywallView: View {
+    let placement: String
     let onClose: () -> Void
     @Environment(PurchaseStore.self) private var store
@@ -10,5 +11,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
+            DashboardPaywall(placement: placement, onClose: onClose)
         } else {
             CustomPaywall(onClose: onClose)
```

**Change `Sources/RootView.swift`**

```diff
--- a/Sources/RootView.swift
+++ b/Sources/RootView.swift
@@ -19,5 +19,5 @@ struct RootView: View {
                     .transition(change)
             case .paywall:
-                PaywallView { model.paywallSeen = true }
+                PaywallView(placement: "onboarding_plan") { model.paywallSeen = true }
                     .transition(change)
             case .finish:
@@ -31,5 +31,5 @@ struct RootView: View {
         .animation(Motion.screen, value: model.stage)
         .sheet(isPresented: $model.showsPaywall) {
-            PaywallView { model.showsPaywall = false }
+            PaywallView(placement: "locked_content") { model.showsPaywall = false }
         }
         .fullScreenCover(item: $model.launch) { launch in
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds, and after the reminder question your Superwall paywall shows, with the name of the plan in the headline and the trainer that was picked.

## 3. Supabase: your database

Rally keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `NameStep.swift` | "Used for your greeting and reminders. It never leaves your phone." |
| `SettingsView.swift` | "Everything Rally stores stays on this phone." |

The paywall makes no such promise. These stay true, because the app only writes to Apple Health: "Rally reads nothing from Health." in `HealthStep.swift`, and the two Health texts in `project.yml`.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers and the settings | `user_id` | `AppModel` | the last button in `OnboardingView.swift`, and when a setting or the plan changes (`SettingsView.swift`, `TimesSheet.swift`, `VoiceSheet.swift`, `PlansView.swift`) | with the user |
| `workout_sessions` | A workout that was finished, or stopped after at least one move | `id` | `WorkoutSession` | `PlayerView.save()` | `ProgressScreen.swift` (one), `SettingsView.deleteHistory()` (all) |
| `own_workouts` | A workout the person made | `id` | `OwnWorkout` | `OwnWorkoutEditor.save()` | `WorkoutDetailView.delete()` |
| `earned_awards` | An award and its date | `user_id,award` | `EarnedAward` | `AwardBook.record()` | `SettingsView.deleteHistory()` (all) |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **`limitations` is about the body** (wrist pain, knee pain, no jumping). It is in the table so that the swaps come back on a new phone. If you do not need that, take the line out of `ProfileRow`: the column stays empty. If you keep it, name it in your privacy policy.
- `calories` is the app's own estimate from the time. Nothing in these tables is read from Apple Health, and nothing read from it may go in later: Apple does not allow that data in advertising or analytics.
- `title` and `name` are the person's own words.
- The streak, the hearts, the totals and the progress of the plan are worked out from the sessions. They have no columns.
- "Delete workout history" removes many rows at once: call `Backend.delete` with `["user_id": …]` for `workout_sessions` and for `earned_awards`.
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
    let name, goal, partner: String
    let fitness_level, move_seconds, rest_seconds: Int
    let limitations: [String]
    let workout_days: [Int]
    let reminder_on: Bool
    let reminder_minutes: Int
    let coach_level: String
    let coach_volume: Double
    let auto_continue, health_on: Bool
    let plan_start: Date
    let appearance: String
    /// Only sent when the onboarding ends. Nil leaves the column as it is.
    let onboarding_done_at: Date?
}

extension AppModel {
    /// The answers and the settings. Save it when the onboarding ends, and again when a setting or the plan changes.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        ProfileRow(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines), goal: goal.rawValue, partner: partner.rawValue,
            fitness_level: level.rawValue, move_seconds: moveSeconds, rest_seconds: restSeconds,
            limitations: limitations.map(\.rawValue).sorted(), workout_days: workoutDays.sorted(),
            reminder_on: reminderOn, reminder_minutes: reminderMinutes,
            coach_level: coachLevel.rawValue, coach_volume: coachVolume, auto_continue: autoContinue, health_on: healthOn,
            plan_start: planStart, appearance: appearance.rawValue, onboarding_done_at: onboardingDoneAt
        )
    }
}

nonisolated struct WorkoutSessionRow: Encodable, Sendable {
    let id: UUID
    let started_at, ended_at: Date
    let workout_id, title: String
    let seconds, moves_done, moves_total, rounds, calories: Int
    let partner: String
    let saved_to_health: Bool
}

extension WorkoutSession {
    var row: WorkoutSessionRow {
        WorkoutSessionRow(
            id: id, started_at: startedAt, ended_at: endedAt, workout_id: workoutID, title: title,
            seconds: seconds, moves_done: movesDone, moves_total: movesTotal, rounds: rounds, calories: calories,
            partner: partner, saved_to_health: savedToHealth
        )
    }
}
```

These two rows are ready. Write the others in the same way, from the table above.

**Change `Sources/Features/Player/PlayerView.swift`**

```diff
--- a/Sources/Features/Player/PlayerView.swift
+++ b/Sources/Features/Player/PlayerView.swift
@@ -58,4 +58,5 @@ struct PlayerView: View {
         UIApplication.shared.isIdleTimerDisabled = true
         player.open()
+        Analytics.track("workout_started", ["workout_id": workoutForAnalytics, "rounds": launch.rounds])
     }
 
@@ -76,4 +77,9 @@ struct PlayerView: View {
     }
 
+    /// The title of a workout that the person made is their own words, so it goes out as "own".
+    private var workoutForAnalytics: String {
+        launch.workout.id.hasPrefix(Workout.ownPrefix) ? "own" : launch.workout.id
+    }
+
     private func save() {
         guard saved == nil, let player, player.movesDone > 0 else { return }
@@ -94,12 +100,18 @@ struct PlayerView: View {
         try? context.save()
         saved = session
-        if model.healthOn {
-            let start = session.startedAt
-            let end = session.endedAt
-            let calories = session.calories
-            Task {
+        if player.isFinished {
+            Analytics.track("workout_completed", ["workout_id": workoutForAnalytics, "minutes": session.minutes, "rounds": launch.rounds])
+        } else {
+            Analytics.track("workout_stopped", ["workout_id": workoutForAnalytics, "moves_done": session.movesDone, "moves_total": session.movesTotal])
+        }
+        let start = session.startedAt
+        let end = session.endedAt
+        let calories = session.calories
+        Task {
+            if model.healthOn {
                 session.savedToHealth = await HealthWriter().save(start: start, end: end, calories: calories)
                 try? context.save()
             }
+            try? await Backend.save(session.row, in: "workout_sessions", key: "id")
         }
     }
```

This change also sends the workout events of step 4.

The end of the onboarding saves `profiles`. This change also sends the events of the onboarding:

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -40,4 +40,10 @@ struct OnboardingView: View {
         .animation(Motion.step, value: step)
         .sensoryFeedback(.impact(weight: .light), trigger: step)
+        .onAppear {
+            if part == .intro { Analytics.track("onboarding_started") }
+        }
+        .onChange(of: step, initial: true) { _, now in
+            Analytics.track("onboarding_step_viewed", ["step": now.rawValue, "step_id": String(describing: now)])
+        }
     }
 
@@ -86,4 +92,7 @@ struct OnboardingView: View {
                     // Again now that the name is known, so reminders greet by name.
                     Reminders.apply(model)
+                    Analytics.track("onboarding_completed")
+                    let profile = model.profileRow(onboardingDoneAt: .now)
+                    Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
                 }
             default:
@@ -116,4 +125,7 @@ struct OnboardingView: View {
         // The next step has no field: close the keyboard first, so it does not cover the step.
         nameIsFocused = false
+        if delta > 0, let answer = answerForAnalytics {
+            Analytics.track("question_answered", ["step": step.rawValue, "question": String(describing: step), "answer": answer])
+        }
         let next = index + delta
         if steps.indices.contains(next) {
@@ -129,4 +141,17 @@ struct OnboardingView: View {
     }
 
+    /// Nil on a page without a question. The name, and everything about the body, is only ever "given".
+    private var answerForAnalytics: String? {
+        switch step {
+        case .welcome, .building, .ready: nil
+        case .goal, .level, .limitations, .name: "given"
+        case .partner: model.partner.rawValue
+        case .days: String(model.workoutDays.count)
+        case .reminder: String(model.reminderMinutes / 60)
+        case .notifications: model.reminderOn ? "on" : "off"
+        case .health: model.healthOn ? "on" : "off"
+        }
+    }
+
     private func enableReminders() {
         isWorking = true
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

`WorkoutSession` and `OwnWorkout` already have such an `id`. Use it.

**The delete button.** This app has "Delete workout history", and "Reset app" only in builds from Xcode. With accounts it needs a button for everybody. This change adds "Delete all data" to Settings:

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -120,4 +120,5 @@ struct SettingsView: View {
                     Section {
                         Button("Delete workout history", systemImage: "trash", role: .destructive) { confirmsDelete = true }
+                        Button("Delete all data", systemImage: "xmark.bin", role: .destructive) { confirmsReset = true }
                     } footer: {
                         Text("Everything \(AppConfig.name) stores stays on this phone.")
@@ -152,15 +153,8 @@ struct SettingsView: View {
                 Text("Your streak, awards, calendar and totals start over. The workouts you made stay. Workouts already saved to Apple Health stay there.")
             }
-            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
-                Button("Reset", role: .destructive) {
-                    deleteHistory()
-                    try? context.delete(model: OwnWorkout.self)
-                    try? context.save()
-                    store.resetMock()
-                    model.reset()
-                    Reminders.apply(model)
-                }
+            .confirmationDialog("Delete all data?", isPresented: $confirmsReset, titleVisibility: .visible) {
+                Button("Delete all data", role: .destructive) { deleteAll() }
             } message: {
-                Text("Clears onboarding, the mock subscription and all workouts.")
+                Text("Your answers, settings, workouts and awards are deleted for good, and \(AppConfig.name) starts again. A subscription goes on until you cancel it in the App Store.")
             }
             .onAppear {
@@ -251,4 +245,24 @@ struct SettingsView: View {
     }
 
+    /// The server first: if that fails nothing is deleted, so a person never believes that the rows are gone.
+    private func deleteAll() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+                return
+            }
+            deleteHistory()
+            try? context.delete(model: OwnWorkout.self)
+            try? context.save()
+            store.resetMock()
+            model.reset()
+            Reminders.apply(model)
+            // Someone who pays still has Pro.
+            await store.start(model: model)
+        }
+    }
+
     private func deleteHistory() {
         try? context.delete(model: WorkoutSession.self)
```

**Check:** finish the onboarding and one workout. `profiles` and `workout_sessions` each have a row. To test without waiting, turn on "Quick timers" in Settings: it is there in builds from Xcode. Then tap "Delete all data": both rows are gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

The steps are in `OnboardingStep.swift`, and each one sends `onboarding_step_viewed`. There are 12. The numbers go to 14, because the paywall and its sheet count as 9 and 10.
Each question also sends `question_answered`. Going back sends the step again.

| Step | `step_id` | What it asks | Answers | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | Start pages, no question | | |
| 2 | `goal` | What do you want from Rally? | never sent, only `given`, because one goal is about weight | `goal` |
| 3 | `partner` | Who do you want to train with? | `juno`, `remy` | `partner` |
| 4 | `level` | How fit are you right now? | never sent, only `given` | `fitness_level` |
| 5 | `limitations` | Anything to work around? | never sent, only `given` | `limitations` |
| 6 | `days` | Which days will you work out? | how many days, `1` to `7` | `workout_days` |
| 7 | `reminder` | When would you like to work out? | the hour, `0` to `23` | `reminder_minutes` |
| 8 | `notifications` | Want a nudge at that time? | `on`, `off` | `reminder_on` |
| 9, 10 | | The paywall, and its sheet "See all plans" | | |
| 11 | `name` | What should your trainer call you? | never sent, only `given` | `name` |
| 12 | `building` | Makes the plan, no question | | |
| 13 | `health` | Save workouts to Apple Health? | `on`, `off` (the switch, never what is in Health) | `health_on` |
| 14 | `ready` | Your plan, with "Start training" | | `onboarding_done_at` |

Someone who has Pro already does not see 9 and 10.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `RallyApp.swift` | |
| `onboarding_started` | Step 1 shows | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingView.go()` | `step`, `question`, `answer` |
| `onboarding_completed` | "Start training" on the last step | `OnboardingView.swift` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `workout_started` | The player opens | `PlayerView.start()` | `workout_id`, `rounds` |
| `workout_completed` | A workout runs to its end. **The main action of this app** | `PlayerView.save()` | `workout_id`, `minutes`, `rounds` |
| `workout_stopped` | A workout is ended early, after at least one move | `PlayerView.save()` | `workout_id`, `moves_done`, `moves_total` |
| `award_earned` | A new award | `PlayerView.save()`, one for each of `newAwards` | `award` |
| `own_workout_saved` | A new workout of your own | `OwnWorkoutEditor.save()`, only when it is new | `moves` (how many) |
| `plan_changed` | Another four-week plan is picked | `PlansView.swift` | |
| `reminders_changed` | The reminder switch in Settings | `SettingsView.setReminders()` | `on` |

`workout_id` is `classic`, `cardio`, `core`, `lower`, `upper` or `quiet`. A workout that the person made is sent as `own`.

**Never send to Mixpanel:** the name, the title of a workout of their own, the goal and the plan it picks, the fitness level, what they work around, calories, or anything from Apple Health.
Superwall gets two words, because the paywall shows them: `plan_title` (the name of the plan, for the headline) and `partner` (`juno` or `remy`, for the picture). `plan_title` follows from the goal: if you do not want to send it, take it out of `DashboardPaywall.swift`, and the headline says "Your plan is ready". Never send Superwall what the person works around.

### The code

`Analytics.swift` is in the app since step 2.

**Change `Sources/RallyApp.swift`**

```diff
--- a/Sources/RallyApp.swift
+++ b/Sources/RallyApp.swift
@@ -13,4 +13,8 @@ struct RallyApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [WorkoutSession.self, OwnWorkout.self, EarnedAward.self])
```

The events of the onboarding are in the change to `OnboardingView.swift` in step 3.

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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `workout_completed`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `AllPlansView.swift`, `PlanRow.swift` and `TrialToggle.swift`, and the private `CustomPaywall` in `PaywallView.swift`, so that `PaywallView` only shows `DashboardPaywall`. Then delete the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. Keep `PlansUnavailable.swift`: `DashboardPaywall` shows it without a connection.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
