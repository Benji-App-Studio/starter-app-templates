# Make Daily Dots yours: accounts, database, events and paywall

Daily Dots runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme DailyDots -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| 1 year | `pro_yearly` | subscription | 1 year | 7 days | $29.99 | `$rc_annual` |
| 1 week | `pro_weekly` | subscription | 1 week | none | $2.99 | `$rc_weekly` |

Put both in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which. The free trial is an introductory offer of the type *Free* on the yearly product.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the price page is drawn by `CustomPaywall.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app. Free without paying: three habits, all prints, one habit's month and year, and the week on Progress.
Locked: a fourth habit, habits to stop, the month and year of all habits, the week against your best week, and the line of your moods.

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
| `onboarding_complete` | After the onboarding, as a full page | `RootView.swift` |
| `locked_content` | Something locked, and "See Pro" on You and in Settings, as a sheet | `RootView.swift`, when `AppModel.paywallRequest` is set; `LocalPaywall.swift` in the habit editor |

The app sends three words with each placement: `title` and `message` name the thing that was tapped, and `feature` is its id (`ProFeature.swift`). The paywall's headline and picture follow them. You can also
use `feature` in an audience of the campaign, for example to show another paywall to people who tap `yearReport`.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = FF7D68
 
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
   DailyDots:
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
    let feature: ProFeature
    let onClose: () -> Void

    @State private var attempt = 0

    /// What the page needs to name the thing that was tapped: its title, the line under it, and its picture.
    private var params: [String: Any] {
        ["title": feature.title, "message": feature.message, "feature": feature.rawValue]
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
            PlansUnavailable { attempt += 1 }
            QuietButton(title: "Not now", action: onClose)
        }
        .inked()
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
@@ -2,6 +2,6 @@ import SwiftUI
 
 /// The soft price page: after the first run, from You and Settings, and whenever something locked is
-/// tapped, which it then names. `onClose` is the X. With a RevenueCat key and
-/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
+/// tapped, which it then names. `onClose` is the X. With a Superwall key the paywall from the dashboard
+/// is shown instead.
 struct PaywallView: View {
     let feature: ProFeature
@@ -14,6 +14,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall()
-                .onDisappear(perform: onClose)
+            DashboardPaywall(placement: isFirstRun ? "onboarding_complete" : "locked_content", feature: feature, onClose: onClose)
         } else {
             CustomPaywall(feature: feature, isFirstRun: isFirstRun, onClose: onClose)
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -38,5 +38,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -48,19 +48,14 @@ protocol PurchaseService: AnyObject {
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
+        service.supportsDashboardPaywall
     }
```

**Change `Sources/Config/PaywallConfig.swift`**

```diff
--- a/Sources/Config/PaywallConfig.swift
+++ b/Sources/Config/PaywallConfig.swift
@@ -4,6 +4,4 @@ import Foundation
 /// keeps up to `freeHabitLimit` habits.
 enum PaywallConfig {
-    /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
     /// What Pro adds, in the order of the price page. Each line is something the app does today.
     static let benefits = [
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- In the practice paywall the middle picture is the person's own first habit. The Superwall page cannot draw it, so it shows a heart.
- The sheet of the onboarding still moves into the app after the paywall closes. Nothing to do for that.

**Check:** the app builds, and after the onboarding your Superwall paywall shows with "Room for every habit". Close it and tap the month on Progress: now it says "See the whole month".

## 3. Supabase: your database

Daily Dots keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `SettingsView.swift` | "Your habits, days, memos and moods are kept only on this iPhone." |

The paywall makes no promise about where the data is, so its text can stay.

### Private by nature

**A mood and its note are about a person's mental health. A habit to stop, such as smoking or alcohol, is about their health too, and a memo can hold anything.** Many laws protect this kind of data more than other data. Before you send it:

- Ask first. Show one clear page, "Keep a copy of my habits?", with Yes and No. With No, return at the start of `Backend.later`: everything the app sends goes through it.
- In App Store Connect › App Privacy, add *Health* and *Sensitive Info* to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.

The code below does not send moods. Leave `mood_entries` empty, or add it after you have the page that asks.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers of the onboarding and the settings | `user_id` | `AppModel` | `RootView.swift`, when one of them changes | with the user |
| `habits` | One habit. **Sensitive** when it is one to stop | `id` | `Habit` | `HabitActions.swift` (new, hidden, archived, order), `HabitEditorView.save()` and `OwnWeeks.swift` | `HabitActions.delete()` |
| `completions` | One day of one habit: the count, a skip, the memo | `user_id,habit_id,day` | `Completion` | `HabitActions.setValue()`, `HabitActions.toggleSkip()` and `HabitActions.setMemo()` | when a skip is taken back on a day without a memo, and with its habit |
| `mood_entries` | One mood with its reasons. **Sensitive** | `id` | `MoodEntry` | `HabitActions.saveMood()` | `HabitActions.delete()` |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **The prints are not saved.** The app counts them from the days, so they are right again when the days are back.
- `Habit.id` and `MoodEntry.id` never change. You do not need to add an id to any model.
- `day` is a day, not a moment. `Completion.day` already has the right text, in the person's own time zone.
- Send a habit before its days, as the code does. `Backend.later` sends one thing after the other, so three quick taps on a glass of water arrive in the right order.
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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,habit_id,day".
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

    /// "Delete all data": the user, and with it every row. Waits for rows that are still on their way.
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
nonisolated struct ProfileRow: Encodable, Equatable, Sendable {
    let profile_name: String
    let goals: [String]
    let first_habit, first_days, first_time, obstacle, first_ink: String?
    let appearance: String
    let reminders_enabled, tip_done: Bool

    /// True after "Delete all data": there is nobody to save.
    var isEmpty: Bool { profile_name.isEmpty && goals.isEmpty && first_habit == nil }
}

extension AppModel {
    /// The answers of the first run and the settings. `RootView` sends it when something in it changes.
    var profileRow: ProfileRow {
        func answer(_ step: OnboardingStep) -> String? { answers[step.rawValue] }
        return ProfileRow(
            profile_name: profileName, goals: Goal.chosen(in: answers).map(\.rawValue),
            first_habit: answer(.first), first_days: answer(.days), first_time: answer(.time),
            obstacle: answer(.stops), first_ink: answer(.ink),
            appearance: appearance.rawValue, reminders_enabled: remindersEnabled, tip_done: tipDone
        )
    }
}

nonisolated struct HabitTableRow: Encodable, Sendable {
    let id: UUID
    let name, icon: String
    let color_index: Int
    let note, kind: String
    let goal: Int
    let unit: String
    let days: [Int]
    let past_days, time_of_day, reminder: String
    let shows_memo, is_hidden, is_archived, in_group: Bool
    let sort_order: Int
    let created_at: Date
}

extension Habit {
    /// Sends the habit to Supabase. Call it after every save on the phone.
    @MainActor func send() {
        let row = HabitTableRow(
            id: id, name: name, icon: icon, color_index: colorIndex, note: note, kind: kindRaw, goal: goal, unit: unit,
            days: days, past_days: pastDays, time_of_day: timeRaw,
            reminder: reminder.map { String(format: "%02d:%02d", $0.hour, $0.minute) } ?? "",
            shows_memo: showsMemo, is_hidden: isHidden, is_archived: isArchived, in_group: inGroup,
            sort_order: sortOrder, created_at: createdAt
        )
        Backend.later { try await Backend.save(row, in: "habits", key: "id") }
    }

    /// Removes the habit and its days from Supabase. Call it before the habit is deleted on the phone.
    @MainActor func remove() {
        let id = id.uuidString.lowercased()
        Backend.later {
            try await Backend.delete(from: "completions", matching: ["habit_id": id])
            try await Backend.delete(from: "habits", matching: ["id": id])
        }
    }
}

nonisolated struct CompletionRow: Encodable, Sendable {
    let habit_id: UUID
    let day: String
    let value: Int
    let skipped: Bool
    let goal: Int?
    let memo: String
    let created_at: Date
}

extension Completion {
    /// Sends one day of a habit. `day` is already written as the table wants it: "2027-01-31", the day on this phone.
    @MainActor func send(for habit: UUID) {
        let row = CompletionRow(habit_id: habit, day: day, value: value, skipped: skipped, goal: goal, memo: memo, created_at: createdAt)
        Backend.later { try await Backend.save(row, in: "completions", key: "user_id,habit_id,day") }
    }

    /// Call it before the day is deleted on the phone.
    @MainActor func remove(for habit: UUID) {
        let values = ["habit_id": habit.uuidString.lowercased(), "day": day]
        Backend.later { try await Backend.delete(from: "completions", matching: values) }
    }
}
```

These three rows are ready. Write the one for moods in the same way, from the table above.

**Change `Sources/Data/HabitActions.swift`**

```diff
--- a/Sources/Data/HabitActions.swift
+++ b/Sources/Data/HabitActions.swift
@@ -20,4 +20,5 @@ enum HabitActions {
         entry.skipped = false
         save(context)
+        entry.send(for: habit.id)
     }
 
@@ -37,5 +38,10 @@ enum HabitActions {
         entry.skipped.toggle()
         if entry.skipped { entry.value = 0 }
-        if !entry.skipped, entry.memo.isEmpty { remove(entry, of: habit, in: context) }
+        if !entry.skipped, entry.memo.isEmpty {
+            entry.remove(for: habit.id)
+            remove(entry, of: habit, in: context)
+        } else {
+            entry.send(for: habit.id)
+        }
         save(context)
     }
@@ -43,6 +49,8 @@ enum HabitActions {
     static func setMemo(_ memo: String, for habit: Habit, on day: Day, in context: ModelContext) {
         if memo.isEmpty, habit.completion(on: day) == nil { return }
-        entry(habit, on: day, in: context).memo = memo
+        let entry = entry(habit, on: day, in: context)
+        entry.memo = memo
         save(context)
+        entry.send(for: habit.id)
     }
 
@@ -58,4 +66,5 @@ enum HabitActions {
         context.insert(habit)
         save(context)
+        habit.send()
     }
 
@@ -77,4 +86,5 @@ enum HabitActions {
         habit.isArchived = archived
         save(context)
+        habit.send()
     }
 
@@ -82,4 +92,5 @@ enum HabitActions {
         habit.isHidden = hidden
         save(context)
+        habit.send()
     }
 
@@ -88,8 +99,10 @@ enum HabitActions {
         for (index, habit) in habits.enumerated() { habit.sortOrder = index }
         save(context)
+        habits.forEach { $0.send() }
     }
 
     /// Removes the habit, its logs, its prints and its reminders.
     static func delete(_ habit: Habit, in context: ModelContext) {
+        habit.remove()
         context.delete(habit)
         save(context)
```

**Change `Sources/Features/Editor/HabitEditorView.swift`**

```diff
--- a/Sources/Features/Editor/HabitEditorView.swift
+++ b/Sources/Features/Editor/HabitEditorView.swift
@@ -257,7 +257,9 @@ struct HabitEditorView: View {
             draft.apply(to: habit, today: model.today)
             HabitActions.save(context)
+            habit.send()
             dismiss()
         } else {
             HabitActions.insert(draft.makeHabit(id: sheetID), in: context)
+            Analytics.track("habit_added", ["source": HabitPresets.all.contains { $0.name == draft.name } ? "pick" : "own"])
             onSave()
         }
```

**Change `Sources/Features/Progress/OwnWeeks.swift`**

```diff
--- a/Sources/Features/Progress/OwnWeeks.swift
+++ b/Sources/Features/Progress/OwnWeeks.swift
@@ -47,4 +47,5 @@ struct OwnWeeks: View {
                     item.habit.inGroup.toggle()
                     HabitActions.save(context)
+                    item.habit.send()
                 } label: {
                     if item.habit.inGroup { Label(item.habit.name, systemImage: "checkmark") } else { Text(item.habit.name) }
```

**Change `Sources/RootView.swift`**

```diff
--- a/Sources/RootView.swift
+++ b/Sources/RootView.swift
@@ -42,4 +42,8 @@ struct RootView: View {
             if entitled { model.paywallRequest = nil }
         }
+        .onChange(of: model.profileRow) { _, row in
+            guard model.onboardingDone, !row.isEmpty else { return }
+            Backend.later { try await Backend.save(row, in: "profiles", key: "user_id") }
+        }
         .sensoryFeedback(trigger: model.entitled) { old, new in !old && new ? .success : nil }
         .preferredColorScheme(model.appearance.colorScheme)
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -95,5 +95,5 @@ struct SettingsView: View {
         .sensoryFeedback(.warning, trigger: isDeleting) { _, new in new }
         .confirmationDialog("Delete all data?", isPresented: $isDeleting, titleVisibility: .visible) {
-            Button("Delete everything", role: .destructive, action: deleteData)
+            Button("Delete everything", role: .destructive, action: deleteEverywhere)
         } message: {
             Text("Every habit with its days, memos and prints, every mood, your name, your answers and all reminders go. This cannot be undone. Your subscription stays.")
@@ -113,4 +113,16 @@ struct SettingsView: View {
     }
 
+    /// The copy in the database goes first. If that fails nothing is gone yet, and the person is told.
+    private func deleteEverywhere() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                deleteData()
+            } catch {
+                notice = Notice(title: "Nothing is deleted yet", message: "Your copy on our server could not be reached. Check your connection and try again.", tone: .failure)
+            }
+        }
+    }
+
     private func deleteData() {
         model.dataGeneration += 1
```

`HabitEditorView` also sends an event here; step 4 lists them all.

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

In this app that button is "Delete all data" in `SettingsView.swift`, and the change above does it: first the database, then the phone. If the database cannot be reached, nothing is deleted and the app says so.

**Check:** finish the onboarding, then tap the round button of your habit. `profiles`, `habits` and `completions` each have one row. Delete the habit: its row and its days are gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 10 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | "Your days print a picture", start page | | |
| 2 | `trial` | "Try it: print three days", no question | | |
| 3 | `goal` | "What do you want more of?" | `energy`, `calm`, `focus`, `movement`, `home`, one or more with a line between them (`energy\|calm`) | `goals` |
| 4 | `first` | "Which habit goes first?" | the name of a habit from the list, for example `Drink water`; one in their own words is only `own` | `first_habit` |
| 5 | `days` | "On which days?" | the weekdays as digits, 0 is Sunday: `0123456` | `first_days` |
| 6 | `time` | "When does it fit best?" | `morning`, `afternoon`, `evening`, `anytime` | `first_time` |
| 7 | `stops` | "What usually stops you?" | `tooBig`, `forget`, `missed`, `bored` | `obstacle` |
| 8 | `ink` | "Pick your ink" | the number of the ink, `0` to `7` (`HabitColor.swift`) | `first_ink` |
| 9 | `plan` | "This could be yours", no question | | the habit itself is a row in `habits` |
| 10 | `reminder` | "Shall Dot remind you?", then the iOS question | sends `reminder_set` | `reminders_enabled` |

After step 10 comes the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `DailyDotsApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingView.advance()` | `step`, `question`, `answer` |
| `reminder_set` | The last page is answered, and when reminders are turned on or off later | `OnboardingView.finish()`, `ReminderSetup.swift` | `on` |
| `onboarding_completed` | The last step ends | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `habit_done` | A day of a habit is done: Dot prints a day of ink. **The main action of this app** | `HabitLog.swift` | `today` (false for an earlier day) |
| `print_finished` | The 20th day: a print for the wall | `HabitLog.swift` | `number` |
| `habit_added` | A new habit is saved | `HabitEditorView.save()` | `source` (`pick`, `own`) |
| `mood_saved` | A mood is saved | `HabitActions.saveMood()` | none, on purpose |

**Never send to Mixpanel:** the name, which habit was done, whether it is a habit to stop, memos, and which mood was chosen or why. The name of a habit already says something about a person's health.
`first_habit` is the one exception: that list holds only everyday habits.

**Superwall gets no word about the person.** Only the title, the line and the id of what was tapped.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/DailyDotsApp.swift`**

```diff
--- a/Sources/DailyDotsApp.swift
+++ b/Sources/DailyDotsApp.swift
@@ -17,4 +17,8 @@ struct DailyDotsApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [Habit.self, Completion.self, MoodEntry.self])
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -55,4 +55,8 @@ struct OnboardingView: View {
         .sensoryFeedback(.impact(weight: .light), trigger: step)
         .sensoryFeedback(.impact(weight: .medium), trigger: trialDays) { old, new in new > old }
+        .onChange(of: step, initial: true) { old, now in
+            if old == now { Analytics.track("onboarding_started") }
+            Analytics.track("onboarding_step_viewed", ["step": number(of: now), "step_id": now.rawValue])
+        }
         .task {
             try? await Task.sleep(for: .milliseconds(450))
@@ -212,6 +216,14 @@ struct OnboardingView: View {
     }
 
+    private func number(of step: OnboardingStep) -> Int {
+        (OnboardingStep.allCases.firstIndex(of: step) ?? 0) + 1
+    }
+
     private func advance() {
         isTyping = false
+        // Only the steps that save an answer have one here. A habit in the person's own words is sent as "own".
+        if let answer = draft.answers[step.rawValue] {
+            Analytics.track("question_answered", ["step": number(of: step), "question": step.rawValue, "answer": answer])
+        }
         switch step {
         case .trial where trialDays < Self.trialLength: printTrialDay()
@@ -245,4 +257,6 @@ struct OnboardingView: View {
         HabitActions.insert(draft.makeHabit(reminder: reminder), in: context)
         model.onboardingDone = true
+        Analytics.track("reminder_set", ["on": model.remindersEnabled])
+        Analytics.track("onboarding_completed")
     }
 }
```

**Change `Sources/Features/Reminders/ReminderSetup.swift`**

```diff
--- a/Sources/Features/Reminders/ReminderSetup.swift
+++ b/Sources/Features/Reminders/ReminderSetup.swift
@@ -21,4 +21,5 @@ enum ReminderSetup {
     static func enable(model: AppModel, context: ModelContext) {
         model.remindersEnabled = true
+        Analytics.track("reminder_set", ["on": true])
         ReminderScheduler.refresh(from: context)
     }
@@ -26,4 +27,5 @@ enum ReminderSetup {
     static func disable(model: AppModel, context: ModelContext) {
         model.remindersEnabled = false
+        Analytics.track("reminder_set", ["on": false])
         ReminderScheduler.refresh(from: context)
     }
```

**Change `Sources/Features/Today/HabitLog.swift`**

```diff
--- a/Sources/Features/Today/HabitLog.swift
+++ b/Sources/Features/Today/HabitLog.swift
@@ -44,7 +44,9 @@ enum HabitLog {
         model.tipDone = true
         if number > InkMath.finished(before) {
+            Analytics.track("print_finished", ["number": number])
             model.finished = FinishedSheet(habitID: habit.id, habitName: habit.name, sheet: habit.sheet(number - 1), number: number, day: day)
         }
         guard !wasMet, habit.isMet(on: day) else { return }
+        Analytics.track("habit_done", ["today": day == today])
         if habit.showsMemo, habit.completion(on: day)?.memo.isEmpty != false {
             model.memoAsk = MemoAsk(habit: habit, day: day)
```

**Change `Sources/Data/HabitActions.swift`**

```diff
--- a/Sources/Data/HabitActions.swift
+++ b/Sources/Data/HabitActions.swift
@@ -99,4 +112,5 @@ enum HabitActions {
         context.insert(MoodEntry(mood: mood, feelings: feelings, impacts: impacts, note: note))
         save(context)
+        Analytics.track("mood_saved")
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `habit_done`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `CustomPaywall.swift`, `PlanCard.swift` and `PaywallHero.swift`, let `PaywallView` show `DashboardPaywall` every time, and take the words that only the old page used out of `PaywallConfig` (`benefits`, `defaultPlan`, `cta`, `trialCTA`). Keep `PlansUnavailable.swift`: it speaks when the page could not load. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
