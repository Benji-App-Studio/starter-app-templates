# Make Nestling yours: accounts, database, events and paywall

Nestling runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Nestling -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Weekly | `pro_weekly` | subscription | 1 week | none | $4.99 | `$rc_weekly` |
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $39.99 | `$rc_annual` |

Put both in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**This app has two free weeks. Decide which ones you want.**

- **The app's own free week** (`TrialConfig.days`). It starts with the first saved entry, asks for no payment, and ends by itself. After it the app is read-only. Apple knows nothing about it.
- **The store's free trial** on the yearly plan. Apple starts it when a person subscribes, and charges them after 7 days.

A person who used the first one can still get the second one from Apple. The button then says "Subscribe", and Apple's own sheet shows the free days.
To give one free week and no more, make `pro_yearly` without a free trial. The paywall then always says "Subscribe", and nothing else changes.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the plans page is drawn by `CustomPlans.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step the page comes from your
Superwall account and looks the same. It stays a **soft** paywall: it never comes by itself after the onboarding, the X always closes it, and after the free week everything can still be read.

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
| `locked_content` | The free week is over and the person wants to add something: a tile, the sleep button, a milestone, "Subscribe" on an entry | `PlansView.swift`, from `Navigator.log()`, `NestHero.swift`, `MilestonesView.swift` and `LogSheet.save()` |
| `subscribe_button` | "See the plans" on the page about the free week, and "Subscribe" in Account › Subscription | `TrialDetailsView.swift` and `AccountSubscriptionView.swift` |

There are no other limits: during the free week everything is open, and a running timer can always be stopped.

After a purchase the paywall closes by itself, because `PlansView` listens to `AppModel.entitled`. The page "Your free trial has started" (`TrialStartedSheet.swift`) is about the
app's own free week. It comes after the first saved entry, not after a purchase, and it stays as it is.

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
@@ -22,5 +22,8 @@ ACCENT_DARK = 8CC5BD
 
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
   Nestling:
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

**New file `Sources/Features/Paywall/DashboardPaywall.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard. It closes from the X, after a purchase, and when the dashboard decides to
/// show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    let placement: String

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ProgressView()
            if isReady {
                PaywallView(
                    placement: placement,
                    onRequestDismiss: { _, _ in dismiss() },
                    onSkippedView: { _ in Color.clear.onAppear { dismiss() } },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            // The button offers the store's free trial only to people who have not used the free week of the app.
            Superwall.shared.setUserAttributes(["free_week_started": model.trialStartedAt != nil])
            isReady = true
        }
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.md) {
            PlansUnavailable { attempt += 1 }
            SecondaryButton(title: "Not now") { dismiss() }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
```

This file is in the app already. Replace all of it.

**Change `Sources/Purchases/PurchaseServiceFactory.swift`**

```diff
--- a/Sources/Purchases/PurchaseServiceFactory.swift
+++ b/Sources/Purchases/PurchaseServiceFactory.swift
@@ -2,14 +2,9 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`, the practice paywall otherwise.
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

**Change `Sources/Features/Paywall/PlansView.swift`**

```diff
--- a/Sources/Features/Paywall/PlansView.swift
+++ b/Sources/Features/Paywall/PlansView.swift
@@ -2,6 +2,8 @@ import SwiftUI
 
 /// The subscription options. Soft: it always has a close button, and closes itself once subscribed.
-/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
+/// With a Superwall key the paywall from the Superwall dashboard is shown.
 struct PlansView: View {
+    /// What opened it, for the Superwall dashboard: a lock, if nothing else is said.
+    var placement = "locked_content"
     @Environment(PurchaseStore.self) private var store
     @Environment(AppModel.self) private var model
@@ -11,5 +13,5 @@ struct PlansView: View {
         Group {
             if store.showsDashboardPaywall {
-                DashboardPaywall()
+                DashboardPaywall(placement: placement)
             } else {
                 CustomPlans()
```

**Change `Sources/Features/Paywall/TrialDetailsView.swift`**

```diff
--- a/Sources/Features/Paywall/TrialDetailsView.swift
+++ b/Sources/Features/Paywall/TrialDetailsView.swift
@@ -65,5 +65,5 @@ struct TrialDetailsView: View {
         .navigationBarTitleDisplayMode(.inline)
         .toolbarVisibility(.visible, for: .navigationBar)
-        .sheet(isPresented: $showsPlans) { PlansView() }
+        .sheet(isPresented: $showsPlans) { PlansView(placement: "subscribe_button") }
         // After a purchase this page is out of date ("7 days left"), so it closes.
         .onChange(of: model.entitled) { _, entitled in
```

**Change `Sources/Features/Account/AccountSubscriptionView.swift`**

```diff
--- a/Sources/Features/Account/AccountSubscriptionView.swift
+++ b/Sources/Features/Account/AccountSubscriptionView.swift
@@ -33,5 +33,5 @@ struct AccountSubscriptionView: View {
             AccountFootnote(text: "Subscriptions are billed and managed by the App Store. Deleting your data never cancels one.")
         }
-        .sheet(isPresented: $showsPlans) { PlansView() }
+        .sheet(isPresented: $showsPlans) { PlansView(placement: "subscribe_button") }
         .manageSubscriptionsSheet(isPresented: $showsManage)
         .noticeAlert($notice)
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. Go to Account › Subscription › Subscribe: your Superwall paywall opens. On a new install the button offers the free trial on the yearly plan. After the first saved entry it says "Subscribe".

## 3. Supabase: your database

**Read this first.** Nestling holds the health of a child and of a parent: feeds, medicine, symptoms, vaccines, weight, mood, and photos. Many countries protect this data by law.
The safest start is to send only `profiles`, without `parent_name`, and to leave the other three tables empty. The app loses nothing by it.
If you do want to send the entries, ask each parent for a clear yes before the first row goes out, and let the app work the same after a no.

Nestling keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `OnboardingFooter.swift` | "Everything you log stays on this iPhone." |
| `OnboardingPage.swift` | "Your name is on your own page. Nothing leaves this iPhone." and "… on a page only you see." |
| `WelcomeNote.swift` | "Everything you write stays on this iPhone." and "Your first week is free, and everything you write stays on this iPhone." |
| `AdvancedSettingsView.swift` | "Everything is stored only on this iPhone. Nothing is sent to a server." and, before deleting, "Removes every baby, entry, photo and reminder from this iPhone and starts over." |
| `ProfileSwitcher.swift` | "Only you see this", two times |
| `EditActivitiesSheet.swift` | "Only you see these. Entries stay when you switch one off." |
| `PaywallConfig.swift` | "Feeds, sleep, diapers and your own recovery, kept privately on this phone." |

- "Only you see this" needs a change too: no other user sees it, but you can, in your Supabase account.
- The last one is on **the paywall**. Change it in `PaywallConfig.swift` and in your Superwall paywall. A true sentence: "Feeds, sleep, diapers and your own recovery, together in one calm place."
  [`setup/superwall-prompt.md`](setup/superwall-prompt.md) has both.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The parent and the settings | `user_id` | `AppModel` | `OnboardingFooter.primary()` at the last step, then `ParentEditor.save()`, `AppModel.startTrialIfNeeded()`, and when a switch in `EditActivitiesSheet.swift`, `AccountView.swift` or `SettingsView.swift` changes | with the user |
| `babies` | A child, or a baby on the way | `id` | `Baby` | `OnboardingDraft.finish()`, `ChildEditor.save()`, and `MainView.settle()` when the baby is born | `ChildEditor.delete()` |
| `log_entries` | One logged moment of a baby or the parent | `id` | `LogEntry` | `LogBook.settle()` | `LogBook.delete()`, and `LogBook.erase()` with a child |
| `reminders` | A reminder that the parent set up | `id` | `Reminder` | `ReminderEditor.save()`, and the switch in `ReminderRow.swift` | `ReminderEditor.delete()`, and `LogBook.erase()` with a child |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql). All three models already have an `id` that never changes, so they need no `remoteID`.

**Privacy**

- `log_entries` is the most private table of the app. Nobody needs to read it to run the business: count people in Mixpanel, and do not open these rows out of interest. Never use them for ads.
- **Notes and titles** are free text. A parent can write anything there. Leave out `notes` and `title` if you do not need them on a second phone.
- **Photos** go to the private bucket `photos` with `Backend.uploadPhoto`. The app makes each one at most 1600 pixels long, so count with about half a megabyte each. Deleting an entry deletes its photo too.
- `profile_id` is a baby's id, or the fixed id `Profile.parentID` for the parent's own page. It cannot be a foreign key, so the app itself deletes a child's entries.
- `birth_date` has no time: send it as text, `2026-04-17`.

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

    /// Removes the files of `uploadPhoto`. A name without a file does no harm.
    static func deletePhotos(named names: [String]) async throws {
        guard let client, !names.isEmpty, let user = try await userID() else { return }
        try await client.storage.from("photos").remove(paths: names.map { "\(user.uuidString.lowercased())/\($0).jpg" })
    }

    /// Sends in the background, one piece of work after the other, so a delete never overtakes the save before it.
    static func queue(_ work: @escaping () async throws -> Void) {
        let before = last
        last = Task {
            await before?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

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
    let parent_name, relationship: String
    let tracks_postpartum: Bool
    let activities: [String]
    let onboarding_done_at: Date?
    let appearance, volume_unit, body_unit, temperature_unit: String
    let day_start_minutes, day_end_minutes: Int
    let trial_started_at: Date?
}

extension AppModel {
    /// The parent and the settings. Save it when the onboarding ends, with the date, and again without the date when
    /// something changes: an empty date is not sent, so the first one stays.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        ProfileRow(
            parent_name: parentName, relationship: relationship.rawValue, tracks_postpartum: tracksPostpartum,
            activities: activities.map(\.rawValue).sorted(), onboarding_done_at: onboardingDoneAt,
            appearance: appearance.rawValue, volume_unit: units.volume.rawValue, body_unit: units.body.rawValue,
            temperature_unit: units.temperature.rawValue, day_start_minutes: dayStartMinutes, day_end_minutes: dayEndMinutes,
            trial_started_at: trialStartedAt
        )
    }
}

/// Sends `null` for an empty value. Without it a stopped timer would go on in the database, and a cleared amount would stay.
nonisolated struct OrNull<Value: Encodable & Sendable>: Encodable, Sendable {
    let value: Value?

    init(_ value: Value?) { self.value = value }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if let value { try container.encode(value) } else { try container.encodeNil() }
    }
}

nonisolated struct LogEntryRow: Encodable, Sendable {
    let id: UUID
    let kind: String
    let profile_id: UUID
    let started_at: Date
    let ended_at: OrNull<Date>
    let left_seconds, right_seconds: Int
    let timer_side: OrNull<String>
    let timer_started_at: OrNull<Date>
    let last_side: OrNull<String>
    let amount_ml: OrNull<Double>
    let left_ml: OrNull<Double>
    let right_ml: OrNull<Double>
    let subtype: OrNull<String>
    let tags: [String]
    let foods: [FoodLog]
    let medications: [MedicationDose]
    let blowout, diaper_rash: Bool
    let intensity: OrNull<String>
    let weight_kg: OrNull<Double>
    let height_cm: OrNull<Double>
    let head_cm: OrNull<Double>
    let temperature_c: OrNull<Double>
    let title, notes: String
    /// Set after `Backend.uploadPhoto`, which returns it.
    var photo_path: OrNull<String>
}

extension LogEntry {
    var row: LogEntryRow {
        LogEntryRow(
            id: id, kind: kindRaw, profile_id: profileID, started_at: start, ended_at: OrNull(end),
            left_seconds: leftSeconds, right_seconds: rightSeconds, timer_side: OrNull(timerSideRaw), timer_started_at: OrNull(timerStartedAt),
            last_side: OrNull(lastSideRaw), amount_ml: OrNull(amountML), left_ml: OrNull(leftML), right_ml: OrNull(rightML), subtype: OrNull(subtype), tags: tags,
            foods: foods, medications: medications, blowout: flagA, diaper_rash: flagB, intensity: OrNull(intensity),
            weight_kg: OrNull(weightKg), height_cm: OrNull(heightCm), head_cm: OrNull(headCm), temperature_c: OrNull(temperatureC),
            title: title, notes: notes, photo_path: OrNull(nil)
        )
    }
}
```

These two rows are ready. Write the others in the same way, from the table above.

**Change `Sources/Domain/LogBook.swift`**

```diff
--- a/Sources/Domain/LogBook.swift
+++ b/Sources/Domain/LogBook.swift
@@ -10,4 +10,5 @@ enum LogBook {
         model.startTrialIfNeeded()
         ReminderScheduler.refresh(context: context, model: model)
+        send(entry)
     }
 
@@ -18,4 +19,5 @@ enum LogBook {
         draft.startTimer(.single)
         let entry = draft.commit(in: context)
+        Analytics.track("entry_added")
         settle(entry, context: context, model: model)
         return entry
@@ -32,9 +34,13 @@ enum LogBook {
 
     static func delete(_ entry: LogEntry, context: ModelContext, model: AppModel) {
-        let copy = LogDraft(entry: entry)
+        let copy = LogDraft(entry: entry), id = entry.id.uuidString
         Notifications.cancelTimerChecks([entry.id])
         context.delete(entry)
         try? context.save()
         ReminderScheduler.refresh(context: context, model: model)
+        Backend.queue {
+            try await Backend.deletePhotos(named: [id])
+            try await Backend.delete(from: "log_entries", matching: ["id": id])
+        }
         model.note = PillNote(text: "\(copy.kind.title) deleted", action: .restore(copy))
     }
@@ -48,4 +54,5 @@ enum LogBook {
         let entries = (try? context.fetch(FetchDescriptor<LogEntry>(predicate: #Predicate { $0.profileID == profile }))) ?? []
         let reminders = (try? context.fetch(FetchDescriptor<Reminder>(predicate: #Predicate { $0.profileID == profile }))) ?? []
+        let photos = entries.filter { $0.photo != nil }.map(\.id.uuidString)
         Notifications.cancelTimerChecks(entries.map(\.id))
         entries.forEach(context.delete)
@@ -53,4 +60,22 @@ enum LogBook {
         try? context.save()
         ReminderScheduler.refresh(context: context, model: model)
+        Backend.queue {
+            try await Backend.deletePhotos(named: photos)
+            for table in ["log_entries", "reminders"] { try await Backend.delete(from: table, matching: ["profile_id": profile.uuidString]) }
+        }
+    }
+
+    /// The photo goes first: the row holds its path. The values are read now, because the entry may be deleted before its turn.
+    private static func send(_ entry: LogEntry) {
+        let photo = entry.photo, id = entry.id.uuidString
+        var row = entry.row
+        Backend.queue {
+            if let photo {
+                row.photo_path = OrNull(try await Backend.uploadPhoto(photo, named: id))
+            } else {
+                try await Backend.deletePhotos(named: [id])
+            }
+            try await Backend.save(row, in: "log_entries", key: "id")
+        }
     }
```

**Change `Sources/Features/Onboarding/OnboardingStep.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingStep.swift
+++ b/Sources/Features/Onboarding/OnboardingStep.swift
@@ -8,4 +8,8 @@ enum OnboardingStep: Int {
     var isQuestion: Bool { self != .welcome && self != .letter }
 
+    /// The step's name in Mixpanel. Only a parent who tracks their own recovery sees `parentActivities`: sending that
+    /// step would send the answer, so it has no name.
+    var eventID: String? { self == .parentActivities ? nil : String(describing: self) }
+
     /// Steps without fields give the room to the nest.
     var hasLargeNest: Bool { !isQuestion || self == .arrival || self == .postpartum }
```

**Change `Sources/Features/Onboarding/OnboardingFooter.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingFooter.swift
+++ b/Sources/Features/Onboarding/OnboardingFooter.swift
@@ -73,19 +73,22 @@ struct OnboardingFooter: View {
         case .arrival:
             draft.setArrival(true)
-            next()
+            goOn()
         case .postpartum:
             model.tracksPostpartum = true
-            next()
+            goOn()
         case .notifications:
             isAsking = true
             Task {
-                await Notifications.requestPermission()
+                let isAllowed = await Notifications.requestPermission()
                 isAsking = false
-                next()
+                goOn(answer: isAllowed ? "on" : "denied")
             }
         case .letter:
             draft.finish(model: model, context: context)
+            Analytics.track("onboarding_completed")
+            let profile = model.profileRow(onboardingDoneAt: .now)
+            Backend.queue { try await Backend.save(profile, in: "profiles", key: "user_id") }
         default:
-            next()
+            goOn()
         }
     }
@@ -94,4 +97,13 @@ struct OnboardingFooter: View {
         if draft.step == .arrival { draft.setArrival(false) }
         if draft.step == .postpartum { model.tracksPostpartum = false }
+        goOn(answer: draft.step == .notifications ? "not_now" : "given")
+    }
+
+    /// The questions are about a baby and a parent's health, so Mixpanel hears that one was answered, never how.
+    /// Only the notifications step sends its answer.
+    private func goOn(answer: String = "given") {
+        if draft.step.isQuestion, let id = draft.step.eventID {
+            Analytics.track("question_answered", ["step": draft.step.rawValue + 1, "question": id, "answer": answer])
+        }
         next()
     }
```

`LogBook` is the one place that every entry goes through, so this is all the entries need. The line with `Analytics` is an event of step 4.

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

In this app that button is "Delete all data" in Account › Help › Advanced settings (`AdvancedSettingsView.deleteAll`). Call it as `Backend.queue { try await Backend.deleteAccount() }`.

**Check:** finish the onboarding and save one entry. `profiles` and `log_entries` each have a row. Start a sleep and stop it: the same row now has `ended_at`, and `timer_started_at` is empty. Delete the entry: the row is gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 9 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`, except step 7. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answers in the app | Sent to Mixpanel | Saved in `profiles` as |
|---|---|---|---|---|---|
| 1 | `welcome` | Start page | | | |
| 2 | `arrival` | Is your baby here yet? | My baby is here, We're expecting | only `given` | in `babies`: `is_born` |
| 3 | `aboutYou` | A little about you | first name; `mother`, `father`, `family`, `nanny`, `other`, `unsaid` | only `given` | `parent_name`, `relationship` |
| 4 | `baby` | Tell us about your baby | name and birthday or due date, for one or more babies | only `given` | in `babies`: `name`, `birth_date` |
| 5 | `babyActivities` | What do you want to track? | `breastfeeding`, `bottle`, `solids`, `combo`, `pumping`, `diapers`, `sleep`, `routines`, `firsts`, `growth`, `milestones`, `medical`, `vaccines` | only `given` | `activities` |
| 6 | `postpartum` | And how are you? | Yes, for me too; Not for me | only `given` | `tracks_postpartum` |
| 7 | none | What helps you? | `hydration`, `nutrition`, `parentHealth`, `mood`, `journal`, `parentRoutines`, `parentSleep` | nothing | `activities` |
| 8 | `notifications` | A nudge when you need it | Turn on notifications, Not now | `on`, `denied` (by the iPhone's question), `not_now` | |
| 9 | `letter` | A letter, no question | | | `onboarding_done_at` |

**Step 7 sends nothing on purpose.** Only a parent who said yes at step 6 sees it, so the event would give away that answer. In your funnel, step 8 follows step 6.

After step 9 the app opens. There is no paywall in the onboarding, so `paywall_viewed` comes days later, and only for a part of the people.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `NestlingApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingFooter.swift` | `step`, `question`, `answer` |
| `onboarding_completed` | "Open the nest" | `OnboardingFooter.primary()` | |
| `entry_added` | Something new is logged, or its timer starts. **The main action of this app** | `LogSheet.swift`, `LogBook.fallAsleep()`, `MilestonesView.swift` | none, on purpose |
| `free_week_started` | The first entry starts the app's own free week | `AppModel.startTrialIfNeeded()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The store's free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `reminder_added` | A new reminder is saved | `ReminderEditor.save()` | `recurring` |
| `guide_opened` | An article opens | `GuideArticleView.swift` | none, on purpose |
| `tab_opened` | A tab is chosen | `TabStrip.swift` | `tab` |
| `data_deleted` | "Delete everything" | `AdvancedSettingsView.swift` | |

**Never send** to Mixpanel or to Superwall:

- The name of a baby or a parent, a birthday or a due date, whether the baby is born, how many babies there are, and the parent's role.
- What was logged: not the kind of entry, no amounts, times, sides, weights, temperatures, medicine, vaccines, symptoms or moods. That a person uses "pumping" or "mood" already says something about their body.
- Notes, titles, photos, the type of a reminder, and which article was read.

So these questions send only `"answer": "given"`: `arrival`, `aboutYou`, `baby`, `babyActivities` and `postpartum`.

**What Superwall gets:** one user attribute, `free_week_started`, yes or no. `DashboardPaywall.swift` sets it just before the paywall opens, because the button may offer the store's free trial
only to a person who has not used the app's own free week. It says nothing about the baby or the parent. It goes to Superwall's servers, like every user attribute, so add no name, no birthday and nothing that was logged, also not to make the headline more personal.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/NestlingApp.swift`**

```diff
--- a/Sources/NestlingApp.swift
+++ b/Sources/NestlingApp.swift
@@ -13,4 +13,8 @@ struct NestlingApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [LogEntry.self, Baby.self, Reminder.self])
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -28,4 +28,9 @@ struct OnboardingView: View {
         .animation(Motion.card, value: keyboardIsUp)
         .sensoryFeedback(.impact(weight: .light), trigger: draft.step)
+        .onAppear { Analytics.track("onboarding_started") }
+        .onChange(of: draft.step, initial: true) { _, step in
+            guard let id = step.eventID else { return }
+            Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": id])
+        }
         .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardIsUp = true }
         .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardIsUp = false }
```

The events `question_answered` and `onboarding_completed` are in the change of `OnboardingFooter.swift` in step 3.

**Change `Sources/Features/Log/LogSheet.swift`**

```diff
--- a/Sources/Features/Log/LogSheet.swift
+++ b/Sources/Features/Log/LogSheet.swift
@@ -202,4 +202,5 @@ struct LogSheet: View {
 
     private func commit() {
+        if draft.isNew { Analytics.track("entry_added") }
         let entry = draft.commit(in: context)
         if openedNew { model.fresh = entry.id }
```

**Change `Sources/Features/Activity/MilestonesView.swift`**

```diff
--- a/Sources/Features/Activity/MilestonesView.swift
+++ b/Sources/Features/Activity/MilestonesView.swift
@@ -112,4 +112,5 @@ struct MilestonesView: View {
             context.insert(entry)
             checked += 1
+            Analytics.track("entry_added")
             try? context.save()
             LogBook.settle(entry, context: context, model: model)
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `entry_added`. Leave out everything with `debug`.

Here `paywall_viewed` is days away from the onboarding, so make that second report within 14 days, and put `entry_added` and `free_week_started` between `onboarding_completed` and `paywall_viewed`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PlansView.swift` show only `DashboardPaywall`, and delete `CustomPlans.swift`, `PlanCard.swift` and `PaywallStyle.swift`, with the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. Keep `PaywallConfig.benefits` and `BenefitRow.swift` (the page about the free week shows them) and `PlansUnavailable.swift` (the new paywall shows it without a connection).

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
