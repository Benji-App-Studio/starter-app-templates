# Make Ebbly yours: accounts, database, events and paywall

Ebbly runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Ebbly -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $49.99 | `$rc_annual` |
| Monthly | `pro_monthly` | subscription | 1 month | none | $9.99 | `$rc_monthly` |

Put both in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.
The free trial is an introductory offer of the type *Free* on the yearly product.

The app can write Mindful Minutes to Apple Health. If you keep that, say in the App Review notes where the switch is: Settings › Apple Health. If you do not want it, take out `MindfulMinutes.swift`, its group in
`SettingsView.swift`, the call in `PlayerView.swift`, and the Health lines in `project.yml`.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the plans page is drawn by `PaywallView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your Superwall account and looks the same.
It stays a **hard** paywall: it has no X, and nothing after the first run opens without a plan. The breath that people try in the first run is free.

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

5. Make one campaign, "Main", with the placement below. Give it your paywall, for everyone without the `pro` entitlement, at 100%, with no holdout.

| Placement | When it shows | In the code |
|---|---|---|
| `onboarding_complete` | After the first run, and at every start without a plan, as a full page | `DashboardPaywall.swift` |

**Nobody gets in when the campaign shows nothing.** The paywall is the only door. So while the campaign is off, or its audience leaves somebody out, that person sees "The App Store does not answer" with Try again and Restore.

**In the app**

Your key: in Superwall open Settings › Keys and copy the **public API key** (it starts with `pk_`). It is made to be inside an app. Paste it yourself
into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)). Without the key the app goes back to practice purchases.

RevenueCat leaves the app in this step, because Superwall now does the buying, the trial check and Restore. Two services that both decide who has paid would disagree.

That is so in a test build only. **A release build without a key sells nothing**, on purpose: the practice store would give the app away. If your TestFlight build says "The App Store does not answer", look for `SUPERWALL_API_KEY` first.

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
@@ -20,6 +20,9 @@ ACCENT_DARK = F08A70
 
-// RevenueCat public iOS key. Put it in Secrets.xcconfig (git-ignored, copy Secrets.example.xcconfig).
-// With no key a test build uses a built-in practice purchase, so everything runs out of the box.
-// A release build without a key sells nothing.
-REVENUECAT_API_KEY =
+// Public keys of your services. Paste the values into Secrets.xcconfig (git-ignored, copy Secrets.example.xcconfig).
+// Keep these lines above the include: it puts your values in. An empty key turns that service off.
+// A release build without a Superwall key sells nothing.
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
   Ebbly:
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
    /// Everything this app sells is a plan, so any purchase that Apple calls current opens it.
    static func hasPlan() async -> Bool {
        for await case .verified(let purchase) in Transaction.currentEntitlements where purchase.revocationDate == nil {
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

/// The paywall from the Superwall dashboard. It is hard: it has no X, and only a plan or a restore opens the app.
/// `AppModel.entitled` changes then, and `RootView` goes on. When the dashboard shows nothing, the person can try again.
struct DashboardPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @State private var attempt = 0
    @State private var notice: Notice?

    var body: some View {
        ZStack {
            Theme.page
            ProgressView()
            SuperwallKit.PaywallView(
                placement: "onboarding_complete",
                onRequestDismiss: { _, result in if case .declined = result { attempt += 1 } },
                onSkippedView: { _ in failed },
                onErrorView: { _ in failed }
            )
            .id(attempt)
        }
        .ignoresSafeArea()
        .noticeAlert($notice)
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The App Store does not answer.").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            PrimaryButton(title: "Try again") { attempt += 1 }
            Button("Restore") { Task { notice = await store.restore() } }
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.page)
    }
}
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -1,5 +1,5 @@
 import Foundation
 
-/// What a store backend provides. `RevenueCatPurchaseService`, `MockPurchaseService` and `NoPurchaseService` implement it;
+/// What a store backend provides. `SuperwallPurchaseService`, `MockPurchaseService` and `NoPurchaseService` implement it;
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
@@ -2,14 +2,11 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked. Without a key a
-    /// test build buys from the mock, and a release build sells nothing.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`. Without a key a test build buys from the mock, and a release build sells nothing.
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
@@ -2,8 +2,6 @@ import Foundation
 
 /// The words and plans of the paywall. Prices here are only what the practice purchase shows;
-/// real prices come from the App Store through RevenueCat.
+/// real prices come from the App Store through Superwall.
 enum PaywallConfig {
-    /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
     static let headline = "Breathe with your own concertina"
     /// What is inside, as plain facts that can be counted in the app.
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- In the practice paywall the concertina wears the paper of the person's own breath, and flies to its place. The Superwall page shows one still picture, with the same paper for everyone.
- Our own Restore button asks Apple directly. Do not change it to `Superwall.shared.restorePurchases()`: with nothing to restore, Superwall 4.20.1 can stop the app there.
- After a purchase `AppModel.entitled` changes, and the paper cover opens the app. Nothing to do for that.

**Check:** the app builds, and after the first run your Superwall paywall shows with "Breathe with your own concertina". Close the app and open it again: the paywall is still there.

## 3. Supabase: your database

Ebbly keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `SettingsView.swift` | "What you do here stays on this iPhone." The change below says that there is a copy |
| `PaywallConfig.swift` | "No account and no sign-in". It stays true, because the app makes a user without asking for anything. Leave it |

### This is data about a body and a mood

**How somebody feels, and how long they can breathe out, is health data in many countries.** Before you send it:

- Ask first. Show one clear page, "Keep a copy of my sessions?", with Yes and No. With No, do not call `Mirror.shared.start`: every row goes through it, and the answers wait for it too.
- In App Store Connect › App Privacy, add *Health & Fitness* (Health) to what you collect, linked to the user. Never use it for ads.
- To keep the two most private things on the phone, leave them out: `feeling` in `ProfileRecord`, and the lines with `long_breaths` in `Mirror.swift`.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers of the first run, the favorites and the settings. `feeling` is **sensitive** | `user_id` | `Profile` and `AppModel` | When the first run ends, when one of them changes, and at each start | with the user |
| `sessions` | One session of 30 seconds or more | `user_id` and `started_at` | `BreathSession` | When it ends. Also when the person leaves the app in the middle of it; the end then replaces that row | with the user |
| `long_breaths` | One long breath out. **Sensitive** | `user_id` and `measured_at` | `BreathTest` | When the person keeps it | with the user |
| `reminders` | One reminder: a time and its days | `id` | `Reminder` | With each save | When the reminder is deleted |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the screens.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it.
- The app cannot delete just one session or long breath, and the moment they started never changes. So that moment is their key. They need no id.
- `breath_id` is an id of `Catalog.swift`, for example `box-breath`, or of a set, for example `wind-down`. Do not change the ids after your first release; the names may change.
- `hour` and `minute` of a reminder are on the person's own clock. They stay right when the phone goes to another time zone.
- The days in a row, the minutes and the holes in the book are not saved. The app works them out from the sessions.
- Nothing is sent during the first run. When it ends, `Mirror` sends everything once, so people who used your app before this version are also complete.
- When a row could not be sent, the next start sends everything again. One thing stays open: a reminder that was deleted without a connection stays in the database until the person deletes everything.
- Apple Health is not read, and nothing from it goes to the database. `apple_health` only says if the switch is on.
- `AppModel.entitled` is about paying: Superwall knows it.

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
    let goals: [String]
    let feeling: OrNull<String>
    let day_time: String
    let session_minutes: Int
    let favorites: [String]
    let tone, soundscape, room, look: String
    let haptics, voice, apple_health: Bool
}

extension Profile {
    func record(look: Appearance) -> ProfileRecord {
        ProfileRecord(
            goals: goals.map(\.rawValue), feeling: OrNull(feeling.map { "\($0)" }), day_time: dayTime.rawValue,
            session_minutes: dailyMinutes, favorites: favorites, tone: tone.rawValue, soundscape: soundscape.rawValue,
            room: backdrop.rawValue, look: look.rawValue, haptics: vibration, voice: voice, apple_health: healthOn
        )
    }
}

nonisolated struct SessionRecord: Encodable, Sendable {
    let started_at: Date
    let breath_id, title: String
    let seconds, breaths: Int
}

extension BreathSession {
    var record: SessionRecord {
        SessionRecord(started_at: date, breath_id: sourceID, title: title, seconds: seconds, breaths: breaths)
    }
}

nonisolated struct LongBreathRecord: Encodable, Sendable {
    let measured_at: Date
    let seconds: Double
}

extension BreathTest {
    var record: LongBreathRecord { LongBreathRecord(measured_at: date, seconds: seconds) }
}

nonisolated struct ReminderRecord: Encodable, Sendable {
    let id: String
    let hour, minute: Int
    let weekdays: [Int]
    let breath_id: OrNull<String>
    let is_on: Bool
    let made_at: Date
}

extension Reminder {
    /// Nil for a reminder from an old version that has no name yet. `Mirror.start` gives it one.
    var record: ReminderRecord? {
        uid.map {
            ReminderRecord(id: $0, hour: hour, minute: minute, weekdays: weekdays, breath_id: OrNull(exerciseID),
                           is_on: isOn, made_at: created)
        }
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
        let reminders = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
        for reminder in reminders where reminder.uid == nil { reminder.uid = UUID().uuidString }
        try? context.save()
        NotificationCenter.default.addObserver(self, selector: #selector(willSave), name: ModelContext.willSave, object: nil)
        guard !isComplete else { return }
        isComplete = true
        let sessions = (try? context.fetch(FetchDescriptor<BreathSession>())) ?? []
        let breaths = (try? context.fetch(FetchDescriptor<BreathTest>())) ?? []
        send(sessions.map(\.record), to: "sessions", key: "user_id,started_at")
        send(breaths.map(\.record), to: "long_breaths", key: "user_id,measured_at")
        send(reminders.compactMap(\.record), to: "reminders", key: "id")
    }

    func stop() {
        isOn = false
        isComplete = false
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func willSave(_ notification: Notification) {
        guard let context = notification.object as? ModelContext else { return }
        // The values are read now, because the row may be gone before its turn.
        let saved = context.insertedModelsArray + context.changedModelsArray
        send(saved.compactMap { ($0 as? BreathSession)?.record }, to: "sessions", key: "user_id,started_at")
        send(saved.compactMap { ($0 as? BreathTest)?.record }, to: "long_breaths", key: "user_id,measured_at")
        send(saved.compactMap { ($0 as? Reminder)?.record }, to: "reminders", key: "id")
        for id in context.deletedModelsArray.compactMap({ ($0 as? Reminder)?.uid }) {
            later { try await Backend.delete(from: "reminders", matching: ["id": id]) }
        }
    }

    /// In parts of 500 rows, so that years of sessions also fit.
    private func send<Row: Encodable & Sendable>(_ rows: [Row], to table: String, key: String) {
        for first in stride(from: 0, to: rows.count, by: 500) {
            let part = Array(rows[first..<min(first + 500, rows.count)])
            later { try await Backend.save(part, in: table, key: key) }
        }
    }

    private func later(_ work: @escaping () async throws -> Void) {
        Backend.later {
            do { try await work() } catch { self.isComplete = false }
        }
    }
}

/// Starts the mirror when the first run is done, and sends the answers and settings at every start and when one changes.
struct MirrorStarter: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context

    var body: some View {
        Color.clear
            .onChange(of: model.onboardingDone, initial: true) { _, done in
                if done { Mirror.shared.start(context) } else { Mirror.shared.stop() }
            }
            .onChange(of: model.onboardingDone ? profile.record(look: model.appearance) : nil, initial: true) { _, record in
                guard let record, Mirror.shared.isOn else { return }
                Backend.later { try await Backend.save(record, in: "profiles", key: "user_id") }
            }
    }
}
```

**Change `Sources/EbblyApp.swift`**

```diff
--- a/Sources/EbblyApp.swift
+++ b/Sources/EbblyApp.swift
@@ -25,4 +25,9 @@ struct EbblyApp: App {
                 .environment(stage)
                 .task { await store.start(model: model) }
+                .background { MirrorStarter().environment(model).environment(profile) }
+                .task {
+                    Analytics.track("app_opened")
+                    if model.onboardingDone, let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [BreathSession.self, BreathTest.self, Reminder.self])
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -84,11 +84,5 @@ struct SettingsView: View {
         .onChange(of: profile.healthOn) { _, isOn in if isOn { askHealth() } }
         .confirmationDialog("Delete everything?", isPresented: $asksDelete, titleVisibility: .visible) {
-            Button("Delete everything", role: .destructive) {
-                Task {
-                    await DataWipe.wipe(context, profile: profile)
-                    model.picked = nil
-                    dismiss()
-                }
-            }
+            Button("Delete everything", role: .destructive, action: deleteAll)
         } message: {
             Text("Your book, your long breaths, your reminders, your favorites and your answers are deleted. This cannot be undone. Apple Health is not touched.")
@@ -111,5 +105,5 @@ struct SettingsView: View {
     private var data: some View {
         CardGroup(title: "Data") {
-            Text("What you do here stays on this iPhone.")
+            Text("What you do here is on this iPhone, with a copy in our database.")
                 .font(Theme.Typeface.callout)
                 .foregroundStyle(Theme.secondary)
@@ -128,4 +122,19 @@ struct SettingsView: View {
     }
 
+    /// The database first: nobody may think that everything is gone while it is not.
+    private func deleteAll() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                Mirror.shared.stop()
+                await DataWipe.wipe(context, profile: profile)
+                model.picked = nil
+                dismiss()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+            }
+        }
+    }
+
     /// The switch goes back when Apple Health does not take our minutes.
     private func askHealth() {
```

`EbblyApp` also sends the first event here; step 4 lists them all.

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
The sound and the look stay on the phone. They, and what a person does after that, go up at the next start, as a new user.

**Check:** finish the first run with a long breath and a reminder, and buy a plan: `profiles`, `long_breaths` and `reminders` have one row each. Do a session of one minute: `sessions` has one row with its breaths. Switch the reminder off: `is_on` is false.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The first run, step by step

There are 7 pages in `FirstRunStep.swift`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved as |
|---|---|---|---|---|
| 1 | `welcome` | Start page, no question | | |
| 2 | `feeling` | "How do you feel right now?" | `given`, never the feeling | `profiles.feeling` |
| 3 | `tryIt` | A few breaths to try, no question | | |
| 4 | `goals` | "What do you want it for?" | the goals, for example `sleep, stress` | `profiles.goals` |
| 5 | `longBreath` | One long breath out | `given` or `skipped`, never the seconds | a row in `long_breaths` |
| 6 | `remind` | "When should we remind you?" | `morning`, `afternoon`, `evening`, `none`, or `refused` when the iPhone said no | `profiles.day_time` and a row in `reminders` |
| 7 | `ready` | The breath for this person, no question | | |

After step 7 comes the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `EbblyApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `FirstRunView.swift` | |
| `onboarding_step_viewed` | A step shows | `FirstRunView.swift` | `step`, `step_id` |
| `question_answered` | Continue or Skip under a question | `FirstRunView.trackAnswer()` | `step`, `question`, `answer` |
| `try_out_finished` | The breaths of step 3 were done to the end | `FirstRunView.swift` | |
| `onboarding_completed` | The last step ends | `FirstRunView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying. This paywall has no X, so you should never see it | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | Somebody paid | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `session_started` | Start, or the concertina pulled open | `BreatheView.start()` | `breath`, `minutes` |
| `session_completed` | A session of 30 seconds or more ends. **The main action of this app** | `PlayerView.finish()` | `breath`, `minutes`, `to_the_end` |
| `book_played` | Play on a week of the book | `WeekPage.swift` | |
| `long_breath_kept` | A long breath is kept in the book | `LongBreathSheet.swift` | |
| `reminder_saved` | Save under a reminder | `ReminderSheet.save()` | `new`, `days` |

When iOS closes the app in the middle of a session, the row in `sessions` is there, but `session_completed` was not sent. So Mixpanel can count a few less than the table.

**Never send to Mixpanel:** how a person feels, how many seconds a long breath took, or the time of a reminder.
The goals are sent, because they tell you who your app is for. If they feel too private for your users, send how many were picked instead.

**Superwall gets no word about the person.**

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/Features/FirstRun/FirstRunView.swift`**

```diff
--- a/Sources/Features/FirstRun/FirstRunView.swift
+++ b/Sources/Features/FirstRun/FirstRunView.swift
@@ -49,4 +49,9 @@ struct FirstRunView: View {
         .onChange(of: step, initial: true) { stage.level = PaperedConcertina.rest }
         .onChange(of: measure.step) { _, now in if now == .done { measured = measure.seconds } }
+        .onAppear { Analytics.track("onboarding_started") }
+        .onChange(of: step, initial: true) {
+            Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": "\(step)"])
+        }
+        .onChange(of: tryOut?.state) { _, now in if now == .finished { Analytics.track("try_out_finished") } }
     }
 
@@ -207,5 +212,21 @@ struct FirstRunView: View {
     // MARK: Going on
 
-    private func forward() { if let next = step.next { go(to: next) } }
+    private func forward() {
+        trackAnswer()
+        if let next = step.next { go(to: next) }
+    }
+
+    /// How a person feels and how long they breathe is their own: only that they answered is sent.
+    private func trackAnswer() {
+        let answer: String? = switch step {
+        case .feeling: "given"
+        case .goals: profile.goals.map(\.rawValue).joined(separator: ", ")
+        case .longBreath: measured == nil ? "skipped" : "given"
+        case .remind: wasRefused ? "refused" : remindAt?.rawValue ?? "none"
+        case .welcome, .tryIt, .ready: nil
+        }
+        guard let answer else { return }
+        Analytics.track("question_answered", ["step": step.rawValue + 1, "question": "\(step)", "answer": answer])
+    }
     private func back() { if let previous = step.previous { go(to: previous) } }
 
@@ -244,4 +265,5 @@ struct FirstRunView: View {
         }
         try? context.save()
+        Analytics.track("onboarding_completed")
         model.onboardingDone = true
     }
```

**Change `Sources/Features/Breathe/BreatheView.swift`**

```diff
--- a/Sources/Features/Breathe/BreatheView.swift
+++ b/Sources/Features/Breathe/BreatheView.swift
@@ -55,5 +55,7 @@ struct BreatheView: View {
     private func start() {
         guard model.playing == nil else { return }
-        model.playing = model.plan(for: profile)
+        let plan = model.plan(for: profile)
+        Analytics.track("session_started", ["breath": plan.sourceID, "minutes": plan.minutes])
+        model.playing = plan
     }
```

**Change `Sources/Features/Player/PlayerView.swift`**

```diff
--- a/Sources/Features/Player/PlayerView.swift
+++ b/Sources/Features/Player/PlayerView.swift
@@ -168,4 +168,5 @@ struct PlayerView: View {
         let plan = player.plan, breaths = player.frame.breaths
         guard let session = keep(seconds: seconds) else { return leave(toBook: false) }
+        Analytics.track("session_completed", ["breath": plan.sourceID, "minutes": plan.minutes, "to_the_end": player.state == .finished])
         let all = sessions.contains(session) ? sessions : sessions + [session]
         let today = BookWeek.pages(of: all)[0]
```

**Change `Sources/Features/Book/WeekPage.swift`**

```diff
--- a/Sources/Features/Book/WeekPage.swift
+++ b/Sources/Features/Book/WeekPage.swift
@@ -39,5 +39,9 @@ struct WeekPage: View {
                 .accessibilityHint("Shows the sessions")
                 if !week.holes.isEmpty {
-                    Button { if isPlaying { music.stop() } else { music.play(week) } } label: {
+                    Button {
+                        if isPlaying { return music.stop() }
+                        music.play(week)
+                        Analytics.track("book_played")
+                    } label: {
                         Label(isPlaying ? "Stop" : "Play", systemImage: isPlaying ? "stop.fill" : "play.fill")
                             .font(Theme.Typeface.callout.weight(.bold))
```

**Change `Sources/Features/Book/LongBreathSheet.swift`**

```diff
--- a/Sources/Features/Book/LongBreathSheet.swift
+++ b/Sources/Features/Book/LongBreathSheet.swift
@@ -26,4 +26,5 @@ struct LongBreathSheet: View {
                     context.insert(BreathTest(date: .now, seconds: measure.seconds))
                     try? context.save()
+                    Analytics.track("long_breath_kept")
                     dismiss()
                 }
```

**Change `Sources/Features/Settings/ReminderSheet.swift`**

```diff
--- a/Sources/Features/Settings/ReminderSheet.swift
+++ b/Sources/Features/Settings/ReminderSheet.swift
@@ -98,4 +98,5 @@ struct ReminderSheet: View {
         let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
         let hour = parts.hour ?? 12, minute = parts.minute ?? 0
+        Analytics.track("reminder_saved", ["new": reminder == nil, "days": days.count])
         if let reminder {
             reminder.hour = hour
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `session_completed`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView` show `DashboardPaywall` every time. Delete `PlanTile.swift` and `FeatureRow.swift`, and what Xcode then shows as missing: only the old page used them. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
