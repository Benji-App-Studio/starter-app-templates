# Make Tallyo yours: accounts, database, events and paywall

Tallyo runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Tallyo -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Lifetime | `pro_lifetime` | non-consumable | for ever | none | $9.99 | `$rc_lifetime` |

This is one payment, not a subscription, so you make it under **In-App Purchases** and not under Subscriptions. The last column is the plan's name in `PaywallConfig.swift`.

**Check:** it says *Ready to Submit*.

## 2. Superwall: the real paywall

Today the price page is drawn by `CustomPaywall.swift`, with the words and the price of `PaywallConfig.swift`. At the end of this step it comes from your Superwall account and looks the same.
It stays a **soft** paywall: the X opens the app. Free without paying: all envelopes, all entries, moving money, the charts, and two accounts.
Locked: a third account, entries that repeat, and the export to CSV.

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
| `onboarding_complete` | After the first run, as a full page | `RootView.swift` |
| `locked_content` | Something locked, and "Get Premium" in Settings, as a sheet | `RootView.swift`, when `AppModel.paywallRequest` is set; `PaywallView.swift` (`pricePage`) for the entry editor and Settings |

The app sends three words with each placement: `title` and `message` name the thing that was tapped, and `feature` is its id (`PremiumFeature.swift`). You can also use `feature` in an audience of the
campaign, for example to show another paywall to people who tap `repeating`.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = E57FA0
 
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
   Tallyo:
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
    let feature: PremiumFeature
    let onClose: () -> Void

    @State private var attempt = 0

    /// What the page needs to name the thing that was tapped.
    private var params: [String: Any] {
        ["title": feature.title, "message": feature.message, "feature": feature.rawValue]
    }

    var body: some View {
        ZStack {
            Theme.paper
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
        .presentationBackground(Theme.paper)
    }

    /// Nobody is held here: the free app is one tap away.
    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The price did not load. Check your connection.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            WashButton(title: "Try again", symbol: "arrow.clockwise") { attempt += 1 }
            QuietButton(title: "Not now", action: onClose)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper)
    }
}
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -2,6 +2,6 @@ import SwiftUI
 
 /// The price page: once after the first run, from Settings, and whenever a locked thing is tapped,
-/// which it then names. It can always be closed. With a RevenueCat key and
-/// `PaywallConfig.style == .revenueCat` the paywall of the dashboard is shown instead.
+/// which it then names. It can always be closed. With a Superwall key the paywall of the dashboard is
+/// shown instead.
 struct PaywallView: View {
     let feature: PremiumFeature
@@ -13,5 +13,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
+            DashboardPaywall(placement: isFirstRun ? "onboarding_complete" : "locked_content", feature: feature, onClose: onClose)
         } else {
             CustomPaywall(feature: feature, isFirstRun: isFirstRun, onClose: onClose)
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -29,5 +29,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -39,19 +39,14 @@ protocol PurchaseService: AnyObject {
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
 /// yearly `PlanConfig`s (packages `$rc_weekly`, `$rc_annual`) to sell subscriptions instead.
 enum PaywallConfig {
-    /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
     /// What Premium adds: the three cards in the envelope. Each one is something the app does today.
     static let benefits: [Benefit] = [
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- In the practice paywall the three cards come out of the envelope one after the other, the card of the tapped thing stands a little higher, and after the purchase the envelope gets a wax seal. The Superwall page shows one still picture and closes at once.
- The envelope still goes over the page when the paywall after the first run closes. Nothing to do for that.

**Check:** the app builds, and after the first run your Superwall paywall shows with "Open the rest of Tallyo". Close it, add a third account on Accounts: now it says "Add another account".

## 3. Supabase: your database

Tallyo keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `HelpContent.swift` | "On this iPhone. Delete all data in Settings removes it." The change below says that there is a copy |

The paywall makes no promise about where the data is, so its text can stay.

### This is about a person's money

**What somebody earns, owes and buys is private, and a note or an account name can say even more, such as a medical debt.** Before you send it:

- Ask first. Show one clear page, "Keep a copy of my budget?", with Yes and No. With No, do not call `Mirror.start()`: everything the app sends about money goes through it, and the settings wait for it too.
- In App Store Connect › App Privacy, add *Financial Info* (Other Financial Info) and *User Content* to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.
- The app asks for no bank login, and nothing here needs one. Keep it like this.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers of the first run and the settings | `user_id` | `AppModel` | When the first run ends, when one of them changes, and at each start | with the user |
| `categories` | One category. With a budget it is an envelope | `id` | `Category` | With each save | When the category is deleted |
| `accounts` | One account, its first balance, and its goal. **Sensitive** | `id` | `Account` | With each save | When the account is deleted, its entries too |
| `entries` | Money out, in, or from one account to another. **Sensitive** | `id` | `Entry` | With each save | When the entry is deleted |
| `envelope_moves` | Money put from one envelope into another | `id` | `EnvelopeMove` | With each save | When one of its two categories is deleted |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the screens.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it. A new model needs two things: a table in `supabase.sql`, and `Mirrored` in `Rows.swift`.
- All four models have an `id` that never changes. You do not need to add one.
- **No balance is saved.** The app works it out from the first balance and the entries, so it is right again when the rows are back. The same goes for what is left in an envelope.
- `day` is the day on the person's own calendar. Use it for sums by month, and not `at`, which is a moment.
- Nothing is sent during the first run. When it ends, `Mirror` sends everything once, so people who used your app before this version are also complete.
- When a row could not be sent, the next start sends everything again. One thing stays open: a row that was deleted without a connection stays in the database until the person deletes all data.
- "Load sample data" in Settings (debug builds only) saves about 150 entries, and with your keys they go to your database.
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
nonisolated struct ProfileRecord: Encodable, Equatable, Sendable {
    let currency, period: String
    let month_start_day, first_weekday: Int
    let second_week_first: Bool
    let fixed_sum: OrNull<Double>
    let carry_over: Bool
    let saves_for: OrNull<String>
    let usual_account_id: OrNull<String>
    let paid_by_default, shows_decimals: Bool
}

extension AppModel {
    var profileRecord: ProfileRecord {
        ProfileRecord(
            currency: currency, period: frequency.rawValue, month_start_day: monthStartDay, first_weekday: firstWeekday,
            second_week_first: shiftsFortnight, fixed_sum: OrNull(autoBudget ? nil : manualBudget), carry_over: carryOver,
            saves_for: OrNull(answers["saveFor"]?.first), usual_account_id: OrNull(defaultAccountID),
            paid_by_default: paidByDefault, shows_decimals: decimals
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

/// A SwiftData model with a table in the database. `Mirror` sends every model that has this.
protocol Mirrored {
    associatedtype Record: Encodable & Sendable
    static var table: String { get }
    var id: UUID { get }
    var record: Record { get }
}

nonisolated struct CategoryRecord: Encodable, Sendable {
    let id: UUID
    let kind, name, symbol: String
    let color, position: Int
    let budget: OrNull<Double>
}

extension Category: Mirrored {
    static let table = "categories"
    var record: CategoryRecord {
        CategoryRecord(id: id, kind: kindRaw, name: name, symbol: symbol, color: colorIndex, position: order, budget: OrNull(limit))
    }
}

nonisolated struct AccountRecord: Encodable, Sendable {
    let id: UUID
    let name, kind: String
    let opening_balance: Double
    let goal: OrNull<Double>
    let position: Int
    let opened_at: Date
}

extension Account: Mirrored {
    static let table = "accounts"
    var record: AccountRecord {
        AccountRecord(id: id, name: name, kind: typeRaw, opening_balance: openingBalance, goal: OrNull(goal), position: order, opened_at: createdAt)
    }
}

nonisolated struct EntryRecord: Encodable, Sendable {
    let id: UUID
    let kind: String
    let amount: Double
    let day: String
    let at: Date
    let category_id, account_id, to_account_id: OrNull<UUID>
    let repeats: String
    let series_id: OrNull<UUID>
    let written_until: OrNull<Date>
    let paid: Bool
    let note: String
    let written_at: Date
}

extension Entry: Mirrored {
    static let table = "entries"
    var record: EntryRecord {
        EntryRecord(
            id: id, kind: kindRaw, amount: amount, day: Self.day(date), at: date,
            category_id: OrNull(category?.id), account_id: OrNull(account?.id), to_account_id: OrNull(toAccount?.id),
            repeats: repeatRaw, series_id: OrNull(seriesID), written_until: OrNull(writtenUntil), paid: paid, note: note, written_at: createdAt
        )
    }

    /// The day on the person's own calendar, as "2027-01-31".
    static func day(_ date: Date) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }
}

nonisolated struct MoveRecord: Encodable, Sendable {
    let id, from_category_id, to_category_id: UUID
    let amount: Double
    let day: String
}

extension EnvelopeMove: Mirrored {
    static let table = "envelope_moves"
    var record: MoveRecord {
        MoveRecord(id: id, from_category_id: fromID, to_category_id: toID, amount: amount, day: Entry.day(date))
    }
}
```

**New file `Sources/Services/Mirror.swift`**

```swift
import SwiftData
import SwiftUI

/// Sends what the app saves. SwiftData says just before each save what is new, changed or deleted, so the
/// screens do not have to know about the database. A new model only needs `Mirrored`, in `Rows.swift`.
final class Mirror: NSObject {
    static let shared = Mirror()

    /// Off in the first run, and after "Delete all data" until the next start.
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
        sendAll(Category.self, from: context)
        sendAll(Account.self, from: context)
        sendAll(Entry.self, from: context)
        sendAll(EnvelopeMove.self, from: context)
    }

    func stop() {
        isOn = false
        isComplete = false
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func willSave(_ notification: Notification) {
        guard let context = notification.object as? ModelContext else { return }
        for case let model as any Mirrored in context.insertedModelsArray + context.changedModelsArray { send(model) }
        for case let model as any Mirrored in context.deletedModelsArray { remove(model) }
    }

    /// The values are read now, because the model may be gone before its turn.
    private func send<Model: Mirrored>(_ model: Model) {
        let record = model.record
        later { try await Backend.save(record, in: Model.table, key: "id") }
    }

    private func sendAll<Model: Mirrored & PersistentModel>(_ type: Model.Type, from context: ModelContext) {
        let records = ((try? context.fetch(FetchDescriptor<Model>())) ?? []).map(\.record)
        for first in stride(from: 0, to: records.count, by: 500) {
            let part = Array(records[first..<min(first + 500, records.count)])
            later { try await Backend.save(part, in: Model.table, key: "id") }
        }
    }

    private func remove<Model: Mirrored>(_ model: Model) {
        let id = model.id.uuidString
        later { try await Backend.delete(from: Model.table, matching: ["id": id]) }
        if model is Account {
            // The app deletes the entries of an account with it.
            later { try await Backend.delete(from: Entry.table, matching: ["account_id": id]) }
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

**Change `Sources/TallyoApp.swift`**

```diff
--- a/Sources/TallyoApp.swift
+++ b/Sources/TallyoApp.swift
@@ -12,4 +12,9 @@ struct TallyoApp: App {
                 .environment(model)
                 .environment(store)
+                .background { MirrorStarter().environment(model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if model.onboardingDone, let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
                 .task { await store.start(model: model) }
         }
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -249,5 +249,18 @@ struct SettingsView: View {
     }
 
+    /// The database first: nobody may think that everything is gone while it is not.
     private func deleteAll() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                Mirror.shared.stop()
+                deleteOnPhone()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+            }
+        }
+    }
+
+    private func deleteOnPhone() {
         model.didDeleteData()
         do {
```

**Change `Sources/Features/Help/HelpContent.swift`**

```diff
--- a/Sources/Features/Help/HelpContent.swift
+++ b/Sources/Features/Help/HelpContent.swift
@@ -53,5 +53,5 @@ enum HelpContent {
                  answer: "Move money from your account to the debt account. What you owe goes down by that amount."),
         Question(question: "Where is my data?",
-                 answer: "On this iPhone. Delete all data in Settings removes it."),
+                 answer: "On this iPhone, with a copy in our database so that you do not lose it. Delete all data in Settings removes both."),
     ]
 }
```

`TallyoApp` also sends the first event here; step 4 lists them all.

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
What a person writes after that, in the same session, goes up at the next start, as a new user.

**Check:** finish the first run: `profiles` has one row, `categories` has the starter categories, and `accounts` has "Default". Write a coffee for 4.50: `entries` has one row. Change it to 5: the same row changes. Delete it: the row is gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The first run, step by step

There are 6 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved as |
|---|---|---|---|---|
| 1 | `welcome` | The envelope with the name, start page | | |
| 2 | `rhythm` | "How often does money come in?" | `week`, `fortnight`, `month` | `profiles.period`, with the first day |
| 3 | `amount` | "How much is there to spend a month?" | `given` or `skipped`, never the amount | `profiles.fixed_sum` |
| 4 | `envelopes` | "Which envelopes do you want?" | how many, for example `5` | `categories.budget` is filled |
| 5 | `fill` | "Fill them", no question | | `categories.budget` |
| 6 | `goal` | "Do you save for something?" | the name of a goal from the list, for example `Vacation`, or `none`. Never the amount | `profiles.saves_for`, and a row in `accounts` |

After step 6 comes the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `TallyoApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingView.next()` | `step`, `question`, `answer` |
| `onboarding_completed` | The last step ends | `OnboardingView.next()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts. Only if you sell a subscription one day | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | Somebody paid | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `entry_added` | A new entry is saved. **The main action of this app** | `EntryEditor.save()` | `kind`, `repeats` |
| `envelopes_filled` | The fill page closes, and something was changed | `FillSheet.swift`, `onDisappear` | `count` |
| `money_moved` | Money goes from one envelope to another | `MoveSheet.move()` | |
| `account_added` | A new account is saved | `AccountEditor.save()` | `group` (`spending`, `savings`, `debt`) |
| `period_opened` | "Open the envelopes" on the page of a new month | `MainView.swift` | |

**Never send to Mixpanel:** an amount, a balance, a note, the name of an account or a category, and the exact kind of a debt. An entry that the app writes itself, because it repeats, is not an event.

**Superwall gets no word about the person.** Only the title, the line and the id of what was tapped.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/Config/OnboardingStep.swift`**

```diff
--- a/Sources/Config/OnboardingStep.swift
+++ b/Sources/Config/OnboardingStep.swift
@@ -3,4 +3,7 @@ enum OnboardingStep: Int, CaseIterable {
     case welcome, rhythm, amount, envelopes, fill, goal
 
+    /// The name of the step in Mixpanel.
+    var id: String { String(describing: self) }
+
     var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
     var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -38,7 +38,11 @@ struct OnboardingView: View {
             LedgerStore.seedIfNeeded(context)
             run = FirstRun(currency: model.currency)
+            Analytics.track("onboarding_started")
         }
         .onChange(of: categories.count, initial: true) { run?.preselect(spending) }
         .onChange(of: run == nil) { run?.preselect(spending) }
+        .onChange(of: step, initial: true) { _, step in
+            Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": step.id])
+        }
         .sensoryFeedback(.selection, trigger: step) { _, _ in model.haptics }
     }
@@ -93,6 +97,10 @@ struct OnboardingView: View {
 
     private func next(_ run: FirstRun) {
+        if let answer = answer(run) {
+            Analytics.track("question_answered", ["step": step.rawValue + 1, "question": step.id, "answer": answer])
+        }
         guard let next = step.next else {
             run.finish(model: model, context: context, categories: spending)
+            Analytics.track("onboarding_completed")
             return
         }
@@ -101,4 +109,15 @@ struct OnboardingView: View {
     }
 
+    /// Never an amount: what somebody earns and owns is nobody's business but theirs.
+    private func answer(_ run: FirstRun) -> String? {
+        switch step {
+        case .welcome, .fill: nil
+        case .rhythm: run.frequency.rawValue
+        case .amount: run.pool > 0 ? "given" : "skipped"
+        case .envelopes: String(run.chosen.count)
+        case .goal: run.goal?.name ?? "none"
+        }
+    }
+
     private func go(_ next: OnboardingStep) {
         UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
```

**Change `Sources/Features/Shared/EntryEditor.swift`**

```diff
--- a/Sources/Features/Shared/EntryEditor.swift
+++ b/Sources/Features/Shared/EntryEditor.swift
@@ -240,4 +240,5 @@ struct EntryEditor: View {
             written = saved
             model.savedCount += 1
+            Analytics.track("entry_added", ["kind": kind.rawValue, "repeats": repeatRule.rawValue])
         }
         saved.kind = kind
```

**Change `Sources/Features/Fill/FillSheet.swift`**

```diff
--- a/Sources/Features/Fill/FillSheet.swift
+++ b/Sources/Features/Fill/FillSheet.swift
@@ -12,4 +12,5 @@ struct FillSheet: View {
     @State private var drafts: [FillDraft] = []
     @State private var loaded = false
+    @State private var hasChanged = false
     @State private var picks = false
     @State private var poolText = ""
@@ -78,5 +79,8 @@ struct FillSheet: View {
             model.manualBudget = Money.parse(new) ?? 0
         }
-        .onDisappear { if model.manualBudget <= 0 { model.autoBudget = true } }
+        .onDisappear {
+            if model.manualBudget <= 0 { model.autoBudget = true }
+            if hasChanged { Analytics.track("envelopes_filled", ["count": drafts.count]) }
+        }
     }
 
@@ -102,5 +106,7 @@ struct FillSheet: View {
         for category in categories where category.kind == .expense {
             let amount = drafts.first { $0.id == category.id }?.amount
-            if category.limit != amount { category.limit = amount }
+            guard category.limit != amount else { continue }
+            category.limit = amount
+            hasChanged = true
         }
         try? context.save()
```

**Change `Sources/Features/Envelope/MoveSheet.swift`**

```diff
--- a/Sources/Features/Envelope/MoveSheet.swift
+++ b/Sources/Features/Envelope/MoveSheet.swift
@@ -167,4 +167,5 @@ struct MoveSheet: View {
             }
             LedgerStore.move(sum, from: source, to: target, date: date, in: context)
+            Analytics.track("money_moved")
             try? await Task.sleep(for: .milliseconds(reduceMotion ? 350 : 950))
             dismiss()
```

**Change `Sources/Features/Shared/AccountEditor.swift`**

```diff
--- a/Sources/Features/Shared/AccountEditor.swift
+++ b/Sources/Features/Shared/AccountEditor.swift
@@ -126,4 +126,5 @@ struct AccountEditor: View {
             target = Account(name: "", type: type, openingBalance: 0, order: (accounts.map(\.order).max() ?? 0) + 1)
             context.insert(target)
+            Analytics.track("account_added", ["group": String(describing: group)])
         }
         target.name = trimmed
```

**Change `Sources/Shell/MainView.swift`**

```diff
--- a/Sources/Shell/MainView.swift
+++ b/Sources/Shell/MainView.swift
@@ -39,5 +39,8 @@ struct MainView: View {
             }
             if fillsAgain {
-                NewPeriodPage { withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { fillsAgain = false } }
+                NewPeriodPage {
+                    Analytics.track("period_opened")
+                    withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { fillsAgain = false }
+                }
                     .shadow(color: Theme.shadow, radius: 18, y: -4)
                     .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .offset(y: 60)))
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

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `CustomPaywall.swift` and `PaywallEnvelope.swift`, let `PaywallView` show `DashboardPaywall` every time, and take `benefits`, `Benefit` and `defaultPlan` out of `PaywallConfig`: only the old page used them. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
