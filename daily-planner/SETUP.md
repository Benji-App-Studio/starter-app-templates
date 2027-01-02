# Make Dayline yours: accounts, database, events and paywall

Dayline runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Dayline -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 3 days | $14.99 | `$rc_annual` |
| Monthly | `pro_monthly` | subscription | 1 month | none | $4.99 | `$rc_monthly` |
| Lifetime | `pro_lifetime` | non-consumable | for ever | none | $49.99 | `$rc_lifetime` |

Put the yearly and the monthly one in one subscription group. Lifetime is one payment: make it under **In-App Purchases**. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.
The free trial is an introductory offer of the type *Free* on the yearly product.

**Check:** all three say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the plans page is drawn by `PaywallView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your Superwall account and looks the same.
It stays a **soft** paywall: the X opens the app. Free without paying: the line, the basket, the shelf, running late, steps, 24 signs, and alerts at the start, at the end and 5 minutes before.
Locked: repeats, your own alerts, and the other 72 signs.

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
| `onboarding_complete` | After the first run, as a full page | `PaywallFlow.swift` |
| `locked_content` | Something locked in the editor, and "Dayline Pro" in Settings, as a sheet | `EditorView.swift` and `SettingsView.swift`, when `AppModel.paywall` is set |

The app sends three words with each placement: `title` and `message` name the thing that was tapped, and `reason` is its id (`PaywallReason.swift`). You can also use `reason` in an audience of the
campaign, for example to show another paywall to people who tap `repeats`.

**In the app**

Your key: in Superwall open Settings › Keys and copy the **public API key** (it starts with `pk_`). It is made to be inside an app. Paste it yourself
into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)). Without the key the app goes back to practice purchases.

RevenueCat leaves the app in this step, because Superwall now does the buying, the trial check and Restore. Two services that both decide who has paid would disagree.

That is so in a test build only. **A release build without a key sells nothing**, on purpose: the practice store would give Pro away. If your TestFlight build says "The App Store does not answer", look for `SUPERWALL_API_KEY` first.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = 8C9BF5
 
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
   Dayline:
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
    func purchase(_ planID: PlanID) async throws -> PurchaseOutcome { .cancelled }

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

/// The paywall from the Superwall dashboard. It closes from its X, after a purchase or a restore, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    let placement: String
    let reason: PaywallReason
    let onClose: () -> Void

    @State private var attempt = 0

    /// What the page needs to name the thing that was tapped: its title, the line under it, and its id.
    private var params: [String: Any] {
        ["title": reason.title, "message": reason.text, "reason": reason.rawValue]
    }

    var body: some View {
        ZStack {
            Theme.background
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
        .presentationBackground(Theme.background)
    }

    /// Nobody is held here: the free app is one tap away.
    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The App Store does not answer.").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            PrimaryButton(title: "Try again") { attempt += 1 }
            Button("Not now", action: onClose)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -17,6 +17,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
-                .onChange(of: model.entitled) { _, entitled in if entitled { onClose() } }
+            DashboardPaywall(placement: isSheet ? "locked_content" : "onboarding_complete", reason: reason, onClose: onClose)
         } else {
             page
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
@@ -11,5 +11,5 @@ protocol PurchaseService: AnyObject {
     /// The entitlement after restoring.
     func restore() async throws -> Bool
-    /// True when the paywall designed in the RevenueCat dashboard can be shown.
+    /// True when the paywall designed in the Superwall dashboard can be shown.
     var supportsDashboardPaywall: Bool { get }
 }
```

**Change `Sources/Purchases/PurchaseServiceFactory.swift`**

```diff
--- a/Sources/Purchases/PurchaseServiceFactory.swift
+++ b/Sources/Purchases/PurchaseServiceFactory.swift
@@ -2,14 +2,12 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked. Without a key a
-    /// test build buys from the mock, and a release build sells nothing.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`. Without a key a test build buys from
+    /// the mock, and a release build sells nothing.
     static func make() -> any PurchaseService {
-        let key = (Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? "")
+        let key = (Bundle.main.object(forInfoDictionaryKey: "SuperwallAPIKey") as? String ?? "")
             .trimmingCharacters(in: .whitespaces)
-        #if canImport(RevenueCat)
         if !key.isEmpty {
-            return RevenueCatPurchaseService(apiKey: key)
+            return SuperwallPurchaseService(apiKey: key)
         }
-        #endif
         #if DEBUG
         return MockPurchaseService()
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
@@ -3,5 +3,4 @@ import Foundation
 /// The words and the plans of the paywall.
 enum PaywallConfig {
-    static let style: PaywallStyle = .custom
     /// Only what the app really has and really locks.
     static let features: [ProFeature] = [
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- In the practice paywall the cloths drop on the three ropes one after the other. The Superwall page shows one still picture.
- After a practice purchase a page says "Pro is open" and offers a reminder before the trial ends. With Superwall the app opens at once. To keep such a reminder, add a
  [trial notification](https://superwall.com/docs/dashboard/dashboard-creating-paywalls/paywall-editor-notifications) to your paywall in the editor.
- The bed sheet still goes over the page when the paywall after the first run closes. Nothing to do for that.

**Check:** the app builds, and after the first run your Superwall paywall shows with "Hang it once. It comes back by itself." Close it, make a new thing and tap "Every day": now the line under the title says that repeats are part of Pro.

## 3. Supabase: your database

Dayline keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `SettingsView.swift` | "Your plan is only on this iPhone." The change below says that there is a copy |

The first run and the paywall make no promise about where the data is, so their text can stay.

### A day plan says a lot about a person

**"Oncologist, 3 PM" is a day plan.** The names and notes of things can hold health, faith, work and other people. Before you send them:

- Ask first. Show one clear page, "Keep a copy of my days?", with Yes and No. With No, do not call `Mirror.shared.start`: every thing goes through it, and the settings wait for it too.
- In App Store Connect › App Privacy, add *User Content* (Other User Content) to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers of the first run and the settings | `user_id` | `AppModel` | When the first run ends, when one of them changes, and at each start | with the user |
| `things` | One thing on the line or in the basket, also the two ends of the day. **Sensitive** | `id` | `PlannerTask` | With each save | When the thing is deleted |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the screens.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it.
- `PlannerTask` has an `id` that never changes. You do not need to add one.
- **A repeating thing is one row for all its days.** The days on which it was done, or taken off the line, are lists in that row. To count what was done in a week, count the days in `done_days`.
- `day` is a day on the person's own calendar, never a moment. It stays right when the phone goes to another time zone. Do not work it out from a date in UTC.
- `start_minute` may pass 1440. 1470 is half past midnight, and belongs to the evening before.
- `day_of_month` is only there for monthly things: 31 stays 31, also when the repeat was changed on February 28.
- How much is planned, and what is free, is not saved. The app works it out.
- Nothing is sent during the first run. When it ends, `Mirror` sends everything once, so people who used your app before this version are also complete.
- When a row could not be sent, the next start sends everything again. One thing stays open: a row that was deleted without a connection stays in the database until the person deletes everything.
- `AppModel.entitled` and `AppModel.paywallDismissed` are about paying: Superwall knows them.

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

    /// Does the work after all earlier work, one after the other. Somebody who taps three times in a second then
    /// never gets the second tap written over the third.
    static func later(_ work: @escaping () async throws -> Void) {
        guard client != nil else { return }
        let earlier = last
        last = Task {
            await earlier?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

    /// "Delete everything": the user, and with it every row. Waits for rows that are still on their way.
    static func deleteAccount() async throws {
        await last?.value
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
nonisolated struct ProfileRecord: Encodable, Equatable, Sendable {
    let wake_minute, bed_minute, day_limit_minutes, first_weekday: Int
    let reminders: Bool
    let default_alerts: [String]
    let color, look: String
}

extension AppModel {
    var profileRecord: ProfileRecord {
        ProfileRecord(
            wake_minute: wakeMinute, bed_minute: bedMinute, day_limit_minutes: dayLimit, first_weekday: firstWeekday,
            reminders: alertsEnabled, default_alerts: defaultAlerts.map(\.id), color: themeColor.rawValue, look: appearance.rawValue
        )
    }
}

nonisolated struct StepRecord: Encodable, Sendable {
    let id: UUID
    let title: String
    let done: Bool
}

nonisolated struct ThingRecord: Encodable, Sendable {
    let id: UUID
    let title, symbol, color: String
    let post, day: OrNull<String>
    let start_minute, minutes: Int
    let repeats: String
    let day_of_month: OrNull<Int>
    let last_day: OrNull<String>
    let skipped_days, done_days: [String]
    let done_in_basket: Bool
    let steps: [StepRecord]
    let step_ticks: [String: [UUID]]
    let alerts: [String]
    let note: String
    let made_at: Date
}

extension PlannerTask {
    static let table = "things"

    var record: ThingRecord {
        // The word "inbox" in the list of days means: done in the basket, without a day on the line.
        let done = completedKeys.filter { $0 != "inbox" }
        return ThingRecord(
            id: id, title: title, symbol: symbol, color: colorRaw, post: OrNull(anchorRaw), day: OrNull(isInBasket ? nil : dayKey),
            start_minute: startMinute, minutes: duration, repeats: repeatRaw, day_of_month: OrNull(monthDay), last_day: OrNull(lastKey),
            skipped_days: skippedKeys, done_days: done, done_in_basket: isInBasket && isDone(on: nil),
            steps: subtasks.map { StepRecord(id: $0.id, title: $0.title, done: $0.isDone) }, step_ticks: ticks,
            alerts: alerts.map(\.id), note: notes, made_at: createdAt
        )
    }
}

/// Writes `null` for nothing. Swift leaves an empty optional out, and then the old value would stay in the database.
nonisolated struct OrNull<Value: Encodable & Equatable & Sendable>: Encodable, Equatable, Sendable {
    let value: Value?

    init(_ value: Value?) { self.value = value }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if let value { try container.encode(value) } else { try container.encodeNil() }
    }
}
```

**New file `Sources/Services/Mirror.swift`**

```swift
import SwiftData
import SwiftUI

/// Sends what the app saves. SwiftData says just before each save what is new, changed or deleted, so the
/// screens do not have to know about the database.
final class Mirror: NSObject {
    static let shared = Mirror()

    /// Off in the first run, and after "Delete everything" until the next start.
    private(set) var isOn = false

    /// False until everything was sent once, and again after a row could not be sent: the next start then
    /// sends everything. The phone always has the right data, so sending twice does no harm.
    private var isComplete: Bool {
        get { UserDefaults.standard.bool(forKey: "backend.complete") }
        set { UserDefaults.standard.set(newValue, forKey: "backend.complete") }
    }

    func start(_ context: ModelContext) {
        guard Backend.client != nil, !isOn else { return }
        isOn = true
        NotificationCenter.default.addObserver(self, selector: #selector(willSave), name: ModelContext.willSave, object: nil)
        guard !isComplete else { return }
        isComplete = true
        let all = (try? context.fetch(FetchDescriptor<PlannerTask>())) ?? []
        let records = all.map(\.record)
        for first in stride(from: 0, to: records.count, by: 500) {
            let part = Array(records[first..<min(first + 500, records.count)])
            later { try await Backend.save(part, in: PlannerTask.table, key: "id") }
        }
    }

    func stop() {
        isOn = false
        isComplete = false
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func willSave(_ notification: Notification) {
        guard let context = notification.object as? ModelContext else { return }
        // The values are read now, because the thing may be gone before its turn.
        for case let task as PlannerTask in context.insertedModelsArray + context.changedModelsArray {
            let record = task.record
            later { try await Backend.save(record, in: PlannerTask.table, key: "id") }
        }
        for case let task as PlannerTask in context.deletedModelsArray {
            let id = task.id.uuidString
            later { try await Backend.delete(from: PlannerTask.table, matching: ["id": id]) }
        }
    }

    private func later(_ work: @escaping () async throws -> Void) {
        Backend.later {
            do { try await work() } catch { self.isComplete = false }
        }
    }
}

/// Starts the mirror when the first run is done, and sends the settings at every start and when one changes.
struct MirrorStarter: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    var body: some View {
        Color.clear
            .onChange(of: model.onboardingDone, initial: true) { _, done in
                if done { Mirror.shared.start(context) } else { Mirror.shared.stop() }
            }
            .onChange(of: model.onboardingDone ? model.profileRecord : nil, initial: true) { _, record in
                guard let record, Mirror.shared.isOn else { return }
                Backend.later { try await Backend.save(record, in: "profiles", key: "user_id") }
            }
    }
}
```

**Change `Sources/App/DaylineApp.swift`**

```diff
--- a/Sources/App/DaylineApp.swift
+++ b/Sources/App/DaylineApp.swift
@@ -13,4 +13,9 @@ struct DaylineApp: App {
                 .environment(model)
                 .environment(store)
+                .background { MirrorStarter().environment(model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if model.onboardingDone, let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
                 .task {
                     notifications.install()
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -69,5 +69,5 @@ struct SettingsView: View {
                 }
                 group("Data") {
-                    Text("Your plan is only on this iPhone.")
+                    Text("Your plan is on this iPhone, with a copy in our database.")
                         .font(Theme.Typeface.subheadline)
                         .foregroundStyle(Theme.secondary)
@@ -107,9 +107,5 @@ struct SettingsView: View {
         }
         .confirmationDialog("Delete everything?", isPresented: $asksDelete, titleVisibility: .visible) {
-            Button("Delete", role: .destructive) {
-                model.opened = nil
-                TaskActions.deleteAll(context: context)
-                dismiss()
-            }
+            Button("Delete", role: .destructive, action: deleteAll)
         } message: {
             Text("The line, the basket and the shelf are emptied. This cannot be undone.")
@@ -128,4 +124,19 @@ struct SettingsView: View {
     }
 
+    /// The database first: nobody may think that everything is gone while it is not.
+    private func deleteAll() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                Mirror.shared.stop()
+                model.opened = nil
+                TaskActions.deleteAll(context: context)
+                dismiss()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+            }
+        }
+    }
+
     // MARK: Groups
```

`DaylineApp` also sends the first event here; step 4 lists them all.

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

In this app that button is "Delete everything" in `SettingsView.swift`, and the change above does it: first the database, then the phone. If the database cannot be reached, nothing is deleted and the app says so.
The settings and the two ends of the day stay on the phone. They, and what a person writes after that, go up at the next start, as a new user.

**Check:** finish the first run with one idea: `profiles` has one row, and `things` has three: that idea and the two ends of the day. Fold the thing: `done_days` has today. Delete it: the row is gone. Tap Undo: it is back.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The first run, step by step

There are 5 pages in `FirstRunView.Page`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved as |
|---|---|---|---|---|
| 1 | `welcome` | Start page, no question | | |
| 2 | `ends` | "Where do we tie the rope?" | `given`, never the hours | `profiles.wake_minute` and `bed_minute` |
| 3 | `size` | "How much is a good day?" | the hours: `4`, `6` or `8` | `profiles.day_limit_minutes` |
| 4 | `things` | "What is on today?" | how many, for example `3`. Never the words | rows in `things` |
| 5 | `alerts` | "Shall we remind you?" | `yes` or `no` | `profiles.default_alerts` |

After step 5 comes the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `DaylineApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `FirstRunView.swift` | |
| `onboarding_step_viewed` | A step shows | `FirstRunView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `FirstRunView.swift` | `step`, `question`, `answer` |
| `onboarding_completed` | The last step ends | `FirstRunView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | Somebody paid | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `thing_added` | A new thing is saved in the editor. **The main action of this app** | `EditorView.store()` | `place` (`line`, `basket`), `repeats` |
| `thing_hung` | Something from the basket or from an earlier day gets a place on the line | `TaskActions.hang()` | |
| `thing_folded` | Something is done | `TaskActions.toggleDone()` | `place` (`line`, `basket`) |
| `line_cleared` | The last open thing of today is done | `LineView.toggle()` | |
| `ran_late` | The wheel moved the rest of the day | `TaskActions.shift()` | `minutes`, `count` |

**Never send to Mixpanel:** the name of a thing, a note, a step, the sign, or the hours of a person's sleep. The ideas of the first run are not sent by name either.

**Superwall gets no word about the person.** Only the title, the line and the id of what was tapped.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/Features/FirstRun/FirstRunView.swift`**

```diff
--- a/Sources/Features/FirstRun/FirstRunView.swift
+++ b/Sources/Features/FirstRun/FirstRunView.swift
@@ -40,5 +40,9 @@ struct FirstRunView: View {
         }
         .sensoryFeedback(.selection, trigger: page)
+        .onChange(of: page, initial: true) {
+            Analytics.track("onboarding_step_viewed", ["step": page.rawValue + 1, "step_id": "\(page)"])
+        }
         .onAppear {
+            Analytics.track("onboarding_started")
             wake = model.wakeMinute
             bed = model.bedMinute
@@ -93,4 +97,5 @@ struct FirstRunView: View {
     private func go(_ step: Int) {
         guard let next = Page(rawValue: page.rawValue + step) else { return }
+        if step > 0 { trackAnswer() }
         goesOn = step > 0
         withAnimation(reduceMotion ? Motion.still : Motion.pull) {
@@ -100,4 +105,11 @@ struct FirstRunView: View {
     }
 
+    /// Says that a question was answered, never the hours of a person's sleep or what they plan.
+    private func trackAnswer(_ answer: String? = nil) {
+        let answers: [Page: String] = [.ends: "given", .size: "\(limit / 60)", .things: "\(picks.count)"]
+        guard let answer = answer ?? answers[page] else { return }
+        Analytics.track("question_answered", ["step": page.rawValue + 1, "question": "\(page)", "answer": answer])
+    }
+
     /// In the last two hours of the day the first line is the one of tomorrow.
     private var firstDay: Date {
@@ -107,4 +119,5 @@ struct FirstRunView: View {
     private func finish(asks: Bool) {
         asking = true
+        trackAnswer(asks ? "yes" : "no")
         Task {
             if asks { _ = await Reminders.requestPermission() }
@@ -120,4 +133,5 @@ struct FirstRunView: View {
             model.tick()
             model.selectedDay = day
+            Analytics.track("onboarding_completed")
             model.onboardingDone = true
         }
```

**Change `Sources/Features/Editor/EditorView.swift`**

```diff
--- a/Sources/Features/Editor/EditorView.swift
+++ b/Sources/Features/Editor/EditorView.swift
@@ -231,4 +231,5 @@ struct EditorView: View {
             context.insert(saved)
             TaskActions.save(context)
+            Analytics.track("thing_added", ["place": saved.isInBasket ? "basket" : "line", "repeats": saved.repeatRaw])
         }
         let moved = original.day != draft.day || original.startMinute != draft.startMinute || original.inBasket != draft.inBasket
```

**Change `Sources/Planner/TaskActions.swift`**

```diff
--- a/Sources/Planner/TaskActions.swift
+++ b/Sources/Planner/TaskActions.swift
@@ -34,4 +34,5 @@ enum TaskActions {
         }
         save(context)
+        if done { Analytics.track("thing_folded", ["place": task.isInBasket ? "basket" : "line"]) }
     }
 
@@ -94,4 +95,5 @@ enum TaskActions {
         if task.duration == 0 { task.duration = 15 }
         save(context)
+        Analytics.track("thing_hung")
         return undo
     }
@@ -128,4 +130,5 @@ enum TaskActions {
         }
         save(context)
+        Analytics.track("ran_late", ["minutes": minutes, "count": tasks.count])
         return undo
     }
```

**Change `Sources/Features/Line/LineView.swift`**

```diff
--- a/Sources/Features/Line/LineView.swift
+++ b/Sources/Features/Line/LineView.swift
@@ -236,4 +236,5 @@ struct LineView: View {
         TaskActions.toggleDone(task, on: day, today: model.today, context: context)
         guard finishes, plan.open == 1, day == model.today else { return }
+        Analytics.track("line_cleared")
         Task {
             // First the last cloth folds, then the birds come.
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `thing_added`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView` show `DashboardPaywall` every time. Delete `PlanTile.swift`, `FeatureRow.swift`, `RepeatingLines.swift` and `ProWelcomeView.swift`, and what Xcode then shows as missing: only the old page used them. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
