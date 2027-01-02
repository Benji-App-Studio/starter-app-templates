# Make Daymood yours: accounts, database, events and paywall

Daymood runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Daymood -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| 1 week | `pro_weekly` | subscription | 1 week | 7 days | $6.99 | `$rc_weekly` |

Put it in one subscription group. The last column is the plan's name in `PaywallConfig.swift`. The free trial is an introductory offer of the type *Free* on this product.
Want another length of trial, or none? Change it here only: the app and the paywall read the days from the store.

**Check:** the product says *Ready to Submit*.

## 2. Superwall: the real paywall

Today the paywall is drawn by `TrialPaywall.swift`, with the words and the price of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: Skip opens the app. Free without paying: the mood cards, the journal, the routine, the breathing,
and the two tests in `PaywallConfig.freeTests` (`personality` and `season`). The other ten tests and quizzes are locked.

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
| `locked_content` | A locked test or quiz, and "Start free trial" in Settings, as a sheet | `MainView.swift`, when `AppModel.presentsPaywall` is true |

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
@@ -20,5 +20,8 @@ ACCENT_DARK = F08A72
 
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
   Daymood:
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
/// The paywall itself is `DashboardPaywall`, and Superwall buys from inside it.
final class SuperwallPurchaseService: PurchaseService {
    private static let productIDs: [PlanID: String] = [.weekly: "pro_weekly"]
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

    /// The paywall shows its own prices. The trial pages of the onboarding and the "free trial" buttons read the days
    /// from here, so they promise a trial only to a person who can have one.
    func plans() async throws -> [Plan] {
        let products = await Superwall.shared.products(for: Set(Self.productIDs.values))
        var plans: [Plan] = []
        for config in PaywallConfig.plans {
            guard let product = products.first(where: { $0.productIdentifier == Self.productIDs[config.id] }) else { continue }
            let canTry = await product.sk2Product?.subscription?.isEligibleForIntroOffer ?? false
            plans.append(Plan(id: config.id, title: config.title, displayPrice: product.localizedPrice, period: config.period,
                              trialDays: canTry && product.hasFreeTrial ? product.trialPeriodDays : nil))
        }
        return plans
    }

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

/// The paywall from the Superwall dashboard. It closes from Skip, after a purchase or a restore, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    @State private var isReady = false
    let placement: String
    let close: () -> Void

    var body: some View {
        ZStack {
            ProgressView()
            if isReady {
                SuperwallKit.PaywallView(
                    placement: placement,
                    onRequestDismiss: { info, result in
                        // Set before the paywall closes: the app then asks about a reminder for the end of the trial.
                        if case .purchased = result, info.isFreeTrialAvailable { model.trialStartedAt = .now }
                        close()
                    },
                    onSkippedView: { _ in Color.clear.onAppear(perform: close) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .paperBackground()
        .onAppear {
            // The button on the paywall reads {{ user.name }}.
            Superwall.shared.setUserAttributes(["name": model.displayName])
            isReady = true
        }
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PlansUnavailable { attempt += 1 }
            QuietButton(title: "Not now", action: close)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .reveal()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper)
    }
}
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -1,13 +1,15 @@
 import SwiftUI
 
-/// The soft paywall: Skip opens the app, locked tests bring it back. With a RevenueCat key and
-/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
+/// The soft paywall: Skip opens the app, locked tests bring it back. With a Superwall key the
+/// paywall from the dashboard is shown instead.
 struct PaywallView: View {
     @Environment(PurchaseStore.self) private var store
+    /// The name of this moment in the Superwall campaign.
+    let placement: String
     let close: () -> Void
 
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(close: close)
+            DashboardPaywall(placement: placement, close: close)
         } else {
             TrialPaywall(close: close)
```

**Change `Sources/RootView.swift`**

```diff
--- a/Sources/RootView.swift
+++ b/Sources/RootView.swift
@@ -73,5 +73,5 @@ struct RootView: View {
                 .transition(.opacity)
         case .paywall:
-            PaywallView { model.paywallDismissed = true }
+            PaywallView(placement: "onboarding_complete") { model.paywallDismissed = true }
                 .transition(.opacity)
                 .task { await buildAppOnce() }
```

**Change `Sources/Features/Main/MainView.swift`**

```diff
--- a/Sources/Features/Main/MainView.swift
+++ b/Sources/Features/Main/MainView.swift
@@ -37,5 +37,5 @@ struct MainView: View {
         .sensoryFeedback(.selection, trigger: model.tab)
         .sheet(isPresented: $model.presentsPaywall) {
-            PaywallView { model.presentsPaywall = false }
+            PaywallView(placement: "locked_content") { model.presentsPaywall = false }
                 .toastHost()
         }
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -17,5 +17,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -27,19 +27,14 @@ protocol PurchaseService: AnyObject {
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
@@ -2,6 +2,4 @@ import Foundation
 
 enum PaywallConfig {
-    /// `.custom` is the paywall in `Features/Paywall`; `.revenueCat` would show the dashboard paywall.
-    static let style: PaywallStyle = .custom
     /// One weekly plan with a free trial.
     static let plans: [PlanConfig] = [
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- **The name goes to Superwall.** The button greets the person ("Alex, Accept Free Trial"), so the app sends the first name as `name`. Put that in your privacy policy. To send no name, take out the line with
  `setUserAttributes` and the name in the prompt.
- After a trial starts, the app asks "Want Us to Remind You When Your Trial Ends?". That still works: `DashboardPaywall` sets `trialStartedAt`.
- The two onboarding pages about the trial show only when the store says that this person can have one.

**Check:** the app builds, and after the onboarding your Superwall paywall shows, with the name on the button.

## 3. Supabase: your database

Daymood keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `SettingsView.swift` | "Everything stays on this device. Deleting removes your entries, routine, results, photo and passcode." |
| `PasscodeLockView.swift` | "Erasing deletes your entries, routine, results, photo and passcode from this device." Say that the copy in your database goes too, and make it true (see the delete button below). |

The paywall makes no promise about where the data is, so its text can stay.

### Private by nature

**A mood, a note, a journal page and the answers of a test about stress or self-esteem are about a person's mental health.** Many laws protect this kind of data more than other data. Before you send it:

- Ask first. Show one clear page, "Keep a copy of my journal?", with Yes and No. With No, call `Backend.save` only for `profiles`, without the name, or not at all.
- In App Store Connect › App Privacy, add *Health* and *Sensitive Info* to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.

You can also leave `check_ins`, `journal_entries` and `test_records` out. The app works without them.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The onboarding answers and the settings | `user_id` | `AppModel`, `ReminderStore`, `FeelingStore`, `ProfileStore` | `OnboardingView.finish()`, and when the profile or a setting changes | with the user |
| `check_ins` | One mood card. **Sensitive** | `id` | `CheckIn` | `MoodEditorView.save()` and `OnboardingView.finish()` | `JournalView.delete()` |
| `journal_entries` | One guided journal. **Sensitive** | `id` | `JournalEntry` | `GuidedJournalView.save()` | `JournalView.delete()` |
| `routine_tasks` | One task of the routine | `id` | `RoutineTask` | `TaskEditorView.save()` and `MainView.addStarters()` | `RoutineLogger.delete()` |
| `routine_logs` | One task on one day | `user_id,task_id,day` | `RoutineLog` | `RoutineLogger.checkOff()`, `RoutineLogger.logFreeBreathing()`, `RoutineLogger.clear()` and `RoutineLogger.toggleSkip()` | with the user |
| `test_records` | One try at a test. **Sensitive** | `id` | `TestRecord` | `TestRunnerView.complete()` | with the user |
| `inbox_items` | A line in the list behind the bell. **Sensitive**: it repeats the name and test results | `id` | `InboxItem` | `MainView.addStarters()`, `MainView.remindTrial()` and `TestRunnerView.complete()` | `InboxView.swift`, when it is swiped away |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **Photos** (`CheckIn.photo` and the profile photo of `ProfileStore`) go to the private bucket `photos` with `Backend.uploadPhoto`. Save the path it returns in `photo_path` or `avatar_path`.
- `InboxItem` is the only model without an id. Add `remoteID` to it, as the rules below say. The others have one.
- `routine_logs` keeps the rows of a deleted task, as the app does: the streak needs them.
- `day` and `celebrated_day` are days, not moments. Send them with `dayText`, or a person far from London gets the wrong day.
- The passcode stays in the phone's keychain. Never send it. `AppModel.entitled` and `AppModel.trialStartedAt` are about paying: Superwall knows them.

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,task_id,day".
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

    static func deletePhoto(named name: String) async throws {
        guard let client, let user = try await userID() else { return }
        try await client.storage.from("photos").remove(paths: ["\(user.uuidString.lowercased())/\(name).jpg"])
    }

    /// "Delete all data": the photos first, then the user and with it every row.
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

/// What goes to Supabase: one struct per table, with the column names of `setup/supabase.sql`.
/// The user id is left out on purpose: the database fills it in from the signed-in user.
nonisolated struct ProfileRow: Encodable, Sendable {
    let profile_name: String
    let age_range: String?
    let liked_tests: [String]
    let onboarding_done_at: Date?
    let appearance: String
    let routine_tip_seen, starters_added: Bool
    let celebrated_day: String?
    let plant_stage: Int
    let inbox_seen_at: Date?
    let reminder_on: Bool
    let reminder_hour: Int
    let feelings_positive, feelings_negative: [String]
}

extension ProfileRow {
    /// Save it when the onboarding ends, and again when the profile or a setting changes. Give the date only the first
    /// time: an empty one is left out, and the date in the table stays.
    @MainActor
    init(model: AppModel, reminders: ReminderStore, feelings: FeelingStore, onboardingDoneAt: Date? = nil) {
        self.init(
            profile_name: model.profileName, age_range: model.ageRange, liked_tests: model.likedTests,
            onboarding_done_at: onboardingDoneAt, appearance: model.appearance.rawValue,
            routine_tip_seen: model.routineTipSeen, starters_added: model.startersAdded,
            celebrated_day: model.celebratedDay?.dayText, plant_stage: model.plantStage, inbox_seen_at: model.inboxSeenAt,
            reminder_on: reminders.isEnabled, reminder_hour: reminders.hour,
            feelings_positive: feelings.positive, feelings_negative: feelings.negative
        )
    }
}

extension Date {
    /// For a column of the type `date`: the day on this phone. A full date would be read as the day in London.
    nonisolated var dayText: String { formatted(.verbatim("\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits)", timeZone: .current, calendar: Calendar(identifier: .gregorian))) }
}

nonisolated struct CheckInRow: Encodable, Sendable {
    let id: UUID
    let date: Date
    let mood: Int
    let note: String
    let feelings, activities: [String]
    var photo_path: String
    let created_at: Date
}

extension CheckIn {
    private var photoName: String { id.uuidString.lowercased() }

    /// Sends the card to Supabase. Call it after every save on the phone.
    func send() {
        let row = CheckInRow(id: id, date: date, mood: mood, note: note, feelings: feelings, activities: activities,
                             photo_path: "", created_at: createdAt)
        let (name, photo) = (photoName, photo)
        Task { try? await Self.send(row, photo: photo, named: name) }
    }

    /// The photo goes first, so the row never points at a photo that is not there.
    private static func send(_ card: CheckInRow, photo: Data?, named name: String) async throws {
        var row = card
        if let photo {
            row.photo_path = try await Backend.uploadPhoto(photo, named: name) ?? ""
        } else {
            try await Backend.deletePhoto(named: name)
        }
        try await Backend.save(row, in: "check_ins", key: "id")
    }

    /// Removes the card and its photo from Supabase. Call it before the card is deleted on the phone.
    func remove() {
        let name = photoName
        Task {
            try? await Backend.deletePhoto(named: name)
            try? await Backend.delete(from: "check_ins", matching: ["id": name])
        }
    }
}
```

These two rows are ready. Write the others in the same way, from the table above.

**Change `Sources/Features/Journal/MoodEditorView.swift`**

```diff
--- a/Sources/Features/Journal/MoodEditorView.swift
+++ b/Sources/Features/Journal/MoodEditorView.swift
@@ -268,4 +268,5 @@ struct MoodEditorView: View {
         if let checkIn {
             draft.write(to: checkIn)
+            checkIn.send()
             toasts.show("Changes Saved")
         } else {
@@ -273,4 +274,6 @@ struct MoodEditorView: View {
             draft.write(to: checkIn)
             context.insert(checkIn)
+            checkIn.send()
+            Analytics.track("mood_logged")
             toasts.show("Mood added")
             if DayMath.isSameDay(draft.date, .now) { model.recordActivity() }
```

**Change `Sources/Features/Journal/JournalView.swift`**

```diff
--- a/Sources/Features/Journal/JournalView.swift
+++ b/Sources/Features/Journal/JournalView.swift
@@ -83,5 +83,7 @@ struct JournalView: View {
     private func delete(_ item: FeedItem) {
         switch item {
-        case .mood(let checkIn): context.delete(checkIn)
+        case .mood(let checkIn):
+            checkIn.remove()
+            context.delete(checkIn)
         case .journal(let entry): context.delete(entry)
         }
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -7,4 +7,6 @@ struct OnboardingView: View {
     @Environment(AppModel.self) private var model
     @Environment(PurchaseStore.self) private var store
+    @Environment(ReminderStore.self) private var reminders
+    @Environment(FeelingStore.self) private var feelings
     @Environment(\.modelContext) private var context
     @Environment(\.accessibilityReduceMotion) private var reduceMotion
@@ -96,7 +115,12 @@ struct OnboardingView: View {
     private func finish() {
         if let mood {
-            context.insert(CheckIn(date: .now, mood: Mood(clamping: mood)))
+            let checkIn = CheckIn(date: .now, mood: Mood(clamping: mood))
+            context.insert(checkIn)
             try? context.save()
+            checkIn.send()
         }
+        Analytics.track("onboarding_completed")
+        let profile = ProfileRow(model: model, reminders: reminders, feelings: feelings, onboardingDoneAt: .now)
+        Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
         model.onboardingDone = true
     }
```

The profile and the first mood are sent at the end of the onboarding. `MoodEditorView` and `OnboardingView` also send an event here; step 4 lists them all.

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

In this app there are two such buttons: "Delete all data" in `SettingsView.swift` and "Erase" in `PasscodeLockView.swift`. Both call `DataReset.eraseEverything`. Call `Backend.deleteAccount()` at both places, **before** the phone is emptied.
If it fails, say so and offer another try: nobody may think that a journal is gone when it is not.

**Check:** finish the onboarding with a mood, then add one mood card with a photo. `profiles` has one row, `check_ins` has two, and the photo is in the bucket. Delete the card: the row and the photo are gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 9 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`. Steps 8 and 9 show only when the person can have a free trial.

| Step | `step_id` | What it asks | Answer that is sent | Saved as |
|---|---|---|---|---|
| 1 | `welcome` | "Create your space", start page | | |
| 2 | `profile` | "Create profile": a name, and a photo if they like | `given` | `profiles.profile_name`, `profiles.avatar_path` |
| 3 | `mood` | "how do you feel right now?" | `given` | a row in `check_ins` |
| 4 | `age` | "Select your age" | `Under 18`, `18-24`, `25-34`, `35-44`, `45-54`, `55-64`, `65+` | `profiles.age_range` |
| 5 | `tests` | "Choose tests that pique your interest!": like or pass on `personality`, `childhood`, `love`, `focus` | how many were liked, `0` to `4` | `profiles.liked_tests` |
| 6 | `value` | A page with a sample test, no question | | |
| 7 | `notify` | "One small nudge a day", then the iOS question | sends `reminder_set` | `profiles.reminder_on`, `profiles.reminder_hour` |
| 8 | `guide` | "Free trial guide", no question | | |
| 9 | `reminder` | The reminder before the trial ends, no question | | |

After the last step comes the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `DaymoodApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | A question is done | `OnboardingView.next()` | `step`, `question`, `answer` |
| `reminder_set` | The iOS question about notifications is answered | `NotifyStep.ask()`, and `SettingsView.setReminder()` | `on`, `hour` |
| `onboarding_completed` | The last step ends | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `mood_logged` | A new mood card is saved. **The main action of this app** | `MoodEditorView.save()` | none, on purpose |
| `journal_saved` | A new guided journal is saved | `GuidedJournalView.save()` | none, on purpose |
| `test_started` | A test or quiz is opened for the first question | `TestDetailView.swift` | `kind` (`test`, `quiz`), `is_free` |
| `test_completed` | The last question is answered | `TestRunnerView.complete()` | `kind`, `is_free` |
| `task_added` | A task is put in the routine | `TaskEditorView.save()` | `source` (`pick`, `custom`) |
| `task_checked` | A task is ticked off | `RoutineRunner.swift` | none, on purpose |
| `breathing_finished` | A breathing session ends | `BreathingView.finish()` | `minutes` |

**Never send to Mixpanel:** the name, the mood, feelings, activities, notes, photos, journal pages, the kind of journal, a task's title, and the answer or result of a test. Also leave out **which** test it was: `overwhelm`, `body` or `esteem`
already says something about a person's mind. The questions `profile` and `mood` send only `given`, and `tests` sends only a number.

**Superwall gets one word about the person:** the first name, as `name`, because the paywall's button shows it. Nothing else goes there. Never send a mood, a feeling or a test to Superwall, also not as a user attribute to choose a paywall by.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/DaymoodApp.swift`**

```diff
--- a/Sources/DaymoodApp.swift
+++ b/Sources/DaymoodApp.swift
@@ -30,4 +30,8 @@ struct DaymoodApp: App {
                 .environment(passcode)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [CheckIn.self, JournalEntry.self, RoutineTask.self, RoutineLog.self,
```

**Change `Sources/Features/Onboarding/OnboardingStep.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingStep.swift
+++ b/Sources/Features/Onboarding/OnboardingStep.swift
@@ -1,9 +1,10 @@
 import Foundation
 
-/// Onboarding's pages, in order. There are no account screens, only a local profile (no sign-in,
-/// nothing leaves the device). The last two talk about the free trial and show only when there is one.
+/// Onboarding's pages, in order. There are no account screens, only a profile (no sign-in). The last two talk about the free trial and show only when there is one.
 enum OnboardingStep: Int, CaseIterable {
     case welcome, profile, mood, age, tests, value, notify, guide, reminder
 
+    var id: String { String(describing: self) }
+
     static func pages(hasTrial: Bool) -> [OnboardingStep] {
         hasTrial ? allCases : allCases.filter { $0 != .guide && $0 != .reminder }
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -35,4 +37,8 @@ struct OnboardingView: View {
         .animation(Motion.respecting(reduceMotion, Motion.step), value: step)
         .sensoryFeedback(.selection, trigger: step)
+        .onAppear { Analytics.track("onboarding_started") }
+        .onChange(of: step, initial: true) { _, now in
+            Analytics.track("onboarding_step_viewed", ["step": now.rawValue + 1, "step_id": now.id])
+        }
     }
 
@@ -78,4 +84,7 @@ struct OnboardingView: View {
 
     private func next() {
+        if let answer = answerForAnalytics {
+            Analytics.track("question_answered", ["step": step.rawValue + 1, "question": step.id, "answer": answer])
+        }
         if let following = pages.first(where: { $0.rawValue > step.rawValue }) {
             step = following
@@ -85,4 +94,14 @@ struct OnboardingView: View {
     }
 
+    /// The name and the mood never leave as an answer, and of the liked tests only how many.
+    private var answerForAnalytics: String? {
+        switch step {
+        case .profile, .mood: "given"
+        case .age: model.ageRange ?? "none"
+        case .tests: String(model.likedTests.count)
+        default: nil
+        }
+    }
+
     private func back() {
         if step == .tests && cardIndex > 0 {
```

**Change `Sources/Features/Onboarding/NotifyStep.swift`**

```diff
--- a/Sources/Features/Onboarding/NotifyStep.swift
+++ b/Sources/Features/Onboarding/NotifyStep.swift
@@ -84,4 +84,5 @@ struct NotifyStep: View {
                 _ = await reminders.turnOn(hour: reminders.hour)
             }
+            Analytics.track("reminder_set", ["on": reminders.isActive, "hour": reminders.hour])
             isAsking = false
             next()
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `mood_logged`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `TrialPaywall.swift`, let `PaywallView` show `DashboardPaywall` every time, and take the words that only the old page used out of `PaywallConfig` (`benefits`, `noCommitment`, `secured`, `footnote`). Keep `plans()` and `PurchaseStore.loadPlans()`: the trial pages of the onboarding read the free days there. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
