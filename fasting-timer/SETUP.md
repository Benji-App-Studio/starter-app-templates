# Make Lean Hours yours: accounts, database, events and paywall

Lean Hours runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Lean Hours -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| 12 months | `pro_yearly` | subscription | 1 year | none | $79.99 | `$rc_annual` |
| 3 months | `pro_quarterly` | subscription | 3 months | none | $29.99 | `$rc_three_month` |
| 1 month | `pro_monthly` | subscription | 1 month | none | $12.99 | `$rc_monthly` |
| 12 months with code | `pro_yearly_code` | subscription | 1 year | none | $39.99 | `offer_annual` |

Put all four in one subscription group, so that a person has one at a time. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.
The fourth plan shows only after a code from `PaywallConfig.codes`. Change those codes to yours: everybody can read the two that come with the template.

**Check:** all four say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the price page is drawn by `PlansView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app. Free without paying: the timer, candles up to 18 hours, the shelf, water, meals, two recipes, and the weight of the last week.
Locked: candles of 20 to 23 hours, the other recipes, and the weight of a month and of all time.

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
| `onboarding_complete` | After the first start | `PlansView.swift`, when `AppModel.stage` is the paywall |
| `locked_content` | Something locked, a code, and "See Pro" on Me | `PlansView.swift`, after `Navigator.askPrice` |

The app sends four words with each placement: `title` and `message` name the thing that was tapped, `reason` is its id (`PaywallReason.swift`), and `picture` is `candles` or `plates`. The paywall follows them. You can also
use `reason` in an audience of the campaign, for example to show another paywall to people who tap `longCandle`.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = 5B86F2
 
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
   LeanHours:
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
    func purchase(_ planID: PlanID) async throws -> PurchaseResult { .cancelled }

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

**New file `Sources/Features/Plans/DashboardPaywall.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard. It closes from its X, after a purchase or a restore, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    /// Kept as it was when the page opened: a purchase changes the stage while the page is still there.
    @State private var placement: String
    private let reason: PaywallReason
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    @State private var isReady = false

    /// With `care` the page talks about recipes only. That is also what it says to everybody who taps a recipe, so Superwall
    /// never learns who has to ask a doctor first.
    init(placement: String, reason: PaywallReason, care: Bool, onClose: @escaping () -> Void) {
        _placement = State(initialValue: placement)
        self.reason = care && reason != .weight ? .recipes : reason
        self.onClose = onClose
    }

    /// What the page needs to name the thing that was tapped.
    private var params: [String: Any] {
        ["title": reason.title, "message": reason.text(care: false), "reason": reason.rawValue, "picture": reason == .recipes ? "plates" : "candles"]
    }

    var body: some View {
        ZStack {
            Theme.page
            ProgressView()
            if isReady {
                SuperwallKit.PaywallView(
                    placement: placement,
                    params: params,
                    onRequestDismiss: { _, result in close(after: result) },
                    onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            // The lower price is for people with a code. Nothing else about the person is sent.
            Superwall.shared.setUserAttributes(["has_code": model.redeemedCode != nil])
            isReady = true
        }
    }

    /// Pro is open before the page closes, so nobody who has just paid sees the plans again.
    private func close(after result: PaywallResult) {
        switch result {
        case .purchased, .restored: model.entitled = true
        default: break
        }
        onClose()
    }

    /// Nobody is held here: the free app is one tap away.
    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The prices did not load").font(Theme.Typeface.title).foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again.").font(Theme.Typeface.body).foregroundStyle(Theme.secondary)
            MainButton(title: "Try again") { attempt += 1 }
            QuietButton(title: "Not now", action: onClose)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.page)
    }
}
```

**Change `Sources/Features/Plans/PlansView.swift`**

```diff
--- a/Sources/Features/Plans/PlansView.swift
+++ b/Sources/Features/Plans/PlansView.swift
@@ -1,5 +1,6 @@
 import SwiftUI
 
-/// What Pro adds and what it costs, on a page on the table. It can always be closed.
+/// What Pro adds and what it costs, on a page on the table. It can always be closed. With a Superwall key the paywall from
+/// the Superwall dashboard is shown instead.
 struct PlansView: View {
     let reason: PaywallReason
@@ -22,5 +23,5 @@ struct PlansView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose).background(Theme.page)
+            DashboardPaywall(placement: model.stage == .paywall ? "onboarding_complete" : "locked_content", reason: reason, care: care, onClose: onClose)
         } else {
             page
```

**Change `Sources/Purchases/PurchaseServiceFactory.swift`**

```diff
--- a/Sources/Purchases/PurchaseServiceFactory.swift
+++ b/Sources/Purchases/PurchaseServiceFactory.swift
@@ -2,14 +2,9 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the practice purchase otherwise.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`, the practice purchase otherwise.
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
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it; screens only talk
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it; screens only talk
 /// to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -11,5 +11,5 @@ protocol PurchaseService: AnyObject {
     /// Whether Pro is active after restoring.
     func restore() async throws -> Bool
-    /// True when the page designed in the RevenueCat dashboard can be shown.
+    /// True when the paywall comes from the Superwall dashboard, false for the practice paywall of the app.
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
@@ -2,11 +2,5 @@ import Foundation
 
 /// The plans and what Pro adds. Prices here are only for the practice purchase; real prices come from the store.
-///
-/// RevenueCat: entitlement `pro`; in the default offering the packages `$rc_annual`, `$rc_three_month`, `$rc_monthly`, and
-/// `offer_annual` for people with a code.
 enum PaywallConfig {
-    /// `.custom` shows the built-in page even with a RevenueCat key; `.revenueCat` shows the one designed in the
-    /// RevenueCat dashboard when a key is set.
-    static let style: PaywallStyle = .custom
     static let plans: [PlanConfig] = [
         PlanConfig(id: .twelveMonths, packageID: "$rc_annual", title: "12 months", months: 12, mockPrice: 79.99),
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- **People who must ask a doctor first see no paywall after the first start**, and nobody offers them a longer candle. When they open the plans themselves, `DashboardPaywall` shows them the page about recipes, the same page that everybody gets after a tap on a recipe. So Superwall never learns who they are. Keep both.
- The code is typed in the app, under Me. Then `user.has_code` is true, and the paywall shows the fourth plan in the place of the first.
- In the practice paywall the candle and Pip stand on the table behind the page, and Pip moves. The Superwall page cannot do that, so it shows a picture of them.

**Check:** the app builds, and after the first start your Superwall paywall shows with "More with Pro". Close it, tap a recipe with "Pro": now it says "All the recipes" and shows two plates. Type a code under Me: the first plan is now "12 months with code".

## 3. Supabase: your database

Lean Hours keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Read this first: these rows are about a person's health

Fasts, meals and weight are health data. In many countries this has stricter rules.

- Name all of it in your privacy policy and in App Store Connect › App Privacy, under *Health & Fitness* and *Contact Info* (the name), before you send the first row. Never use it for ads.
- Ask first. Show one clear page, "Keep a copy of my fasts?", with Yes and No. With No, return at the start of `Backend.later`: everything the app sends goes through it.
- The safest start is `profiles` and `fasts` alone. To leave a table out, take `Mirrored` off its model in `Rows.swift`.
- **The question about health stays on the phone.** The first start asks about pregnancy, diabetes, an eating disorder, medicine and "under 18". The app does not send the answer, and also not the birthday, the sex and the weight goal. They are used on the phone only. Keep it like this.
- A candle of 12 hours is also what many beginners choose, so the length does not say who must ask a doctor. Still, look at the tables in the dashboard as little as you can: the rules keep other users out, but the owner of the project can read every row.

### Promises to change first

The app tells people that their data stays on the phone. From the first row you send, that is not true any more. Change these words **in the same version** that connects Supabase,
together with your privacy policy and App Store Connect › App Privacy. Or leave that data out of Supabase, and keep the promise.

| File | What it says now |
|---|---|
| `MeView.swift` | "Everything stays on this phone." The change below makes it "Your answers about health stay on this phone.", which **stays true** if you keep the answers out as above. |
| `MeView.swift` | "All fasts, meals, weights, water and answers go from this phone." The change below says that the copy on your server goes too. |
| `BodyView.swift` and `OnboardingView.swift` | "It stays on this phone." under "About your body". The height and the weight are sent, so the changes below take the sentence out. |

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers and settings of one person | `user_id` | `AppModel` and `FastingPreferences` | When the first start ends, when one of them changes, and at each start | with the user |
| `fasts` | One fast. Without an end its candle still burns | `id` | `Fast` | With each save | When the fast is deleted |
| `meals` | One meal | `id` | `MealEntry` | With each save | When the meal is deleted |
| `water_days` | The water of one day | `user_id,day` | `DayLog` | With each save | with the user |
| `weight_entries` | One weight | `id` | `WeightEntry` | With each save | When the weight is deleted |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the screens.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it. `ProfileKeeper`, in the same file, does this for the answers and the settings.
- **`Fast`, `MealEntry` and `WeightEntry` had no id.** The changes below give them `remoteID`. Do it before your first release: in an app that people already have, all old rows would get the same id.
- `DayLog` needs no id: its key is the day. In the app a day is a number (`FastCalendar.dayNumber`), in the table a date. It is the day on the person's phone. Its `steps` and `habits` come from an older version, no page uses them, and they are not sent.
- Weights are always in kilograms, water in millilitres and heights in centimetres, also for a person who sees pounds, ounces and feet.
- Days in a row, the longest fast and the average are not saved. The app counts them from the fasts (`FastBook.swift`).
- Undo after a delete makes a new row with a new id.
- "Light it" and "End the fast" in a reminder can run while the app is closed. `Backend.settled()` keeps the app awake until that row is sent.
- A row that could not be sent, because there was no connection, goes up the next time it changes. If your app reads the tables one day, send the rows of the last days again at the start.
- "Load sample data" on Me saves many rows, and with your keys in place they go to your database. It is only in debug builds.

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,day".
    static func save(_ row: some Encodable & Sendable, in table: String, key: String) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).upsert(row, onConflict: key).execute()
    }

    static func delete(from table: String, matching values: [String: String]) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// Does the work after all earlier work, one after the other. A fast that is saved
    /// and deleted at once then never stays behind in the database.
    static func later(_ work: @escaping () async throws -> Void) {
        guard client != nil else { return }
        let earlier = last
        last = Task {
            await earlier?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

    /// Waits until everything is sent. iOS stops the app soon after "Light it" in a reminder.
    static func settled() async { await last?.value }

    /// "Delete all my data": the user, and with it every row. Waits for rows that are still on their way.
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
    let name, experience, activity: String
    let uses_metric, keeps_meals, keeps_weight: Bool
    let height_cm: OrNull<Double>
    let last_bite, first_bite: String
    let water_goal_ml, fasting_hours: Int
    let goal_alert, start_reminder: Bool
    let code: OrNull<String>
    let appearance: String
}

extension ProfileRow {
    /// The answers and the settings. Not here: the health question, the birthday, the sex and the weight goal. The app uses
    /// them on the phone only.
    @MainActor init(_ model: AppModel, _ preferences: FastingPreferences) {
        let profile = model.profile
        self.init(
            name: profile.name, experience: model.answers[Profile.Key.experience] ?? "", activity: profile.activity,
            uses_metric: profile.usesMetric, keeps_meals: profile.keepsMeals, keeps_weight: profile.keepsWeight,
            height_cm: OrNull(profile.heightCm),
            last_bite: Self.time(preferences.startHour * 60 + preferences.startMinute), first_bite: Self.time(profile.eatStart),
            water_goal_ml: profile.waterGoalMl, fasting_hours: preferences.plan.fastHours,
            goal_alert: preferences.endAlert, start_reminder: preferences.startReminder,
            code: OrNull(model.redeemedCode), appearance: model.appearance.rawValue
        )
    }

    /// Minutes after midnight as "20:00".
    private static func time(_ minutes: Int) -> String { String(format: "%02d:%02d", minutes / 60, minutes % 60) }
}

/// Writes `null` for nothing. Swift leaves an empty optional out, and then the old value would stay in the database.
nonisolated struct OrNull<Value: Encodable & Sendable>: Encodable, Sendable {
    let value: Value?

    init(_ value: Value?) { self.value = value }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if let value { try container.encode(value) } else { try container.encodeNil() }
    }
}

extension OrNull: Equatable where Value: Equatable {}

/// A SwiftData model with a table in the database. `Mirror` sends every model that has this.
protocol Mirrored {
    static var table: String { get }
    /// The primary key of the table.
    static var key: String { get }
    var row: any Encodable & Sendable { get }
    /// What finds this row again, to delete it.
    var match: [String: String] { get }
}

nonisolated struct FastRow: Encodable, Sendable {
    let id: UUID
    let plan: String
    let goal_hours: Int
    let started_at: Date
    let ended_at: OrNull<Date>
    let mood: OrNull<Int>
}

extension Fast: Mirrored {
    static let table = "fasts", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable {
        FastRow(id: remoteID, plan: protocolID, goal_hours: goalHours, started_at: startedAt, ended_at: OrNull(endedAt), mood: OrNull(mood))
    }
}

nonisolated struct MealRow: Encodable, Sendable {
    let id: UUID
    let eaten_at: Date
    let meal, name, portion: String
    let calories: Int
    let carbs, protein, fat: Double
    let is_favorite: Bool
}

extension MealEntry: Mirrored {
    static let table = "meals", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable {
        MealRow(id: remoteID, eaten_at: date, meal: slot, name: name, portion: portion, calories: kilocalories, carbs: carbs, protein: protein, fat: fat, is_favorite: isFavorite)
    }
}

nonisolated struct WeightRow: Encodable, Sendable {
    let id: UUID
    let weighed_at: Date
    let kg: Double
}

extension WeightEntry: Mirrored {
    static let table = "weight_entries", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable { WeightRow(id: remoteID, weighed_at: date, kg: kilograms) }
}

nonisolated struct WaterRow: Encodable, Sendable {
    let day: String
    let milliliters: Int
}

extension DayLog: Mirrored {
    static let table = "water_days", key = "user_id,day"
    /// The day as the phone names it, "2027-01-31".
    private var dayText: String { Profile.text(from: FastCalendar.date(ofDay: day)) }
    var match: [String: String] { ["day": dayText] }
    var row: any Encodable & Sendable { WaterRow(day: dayText, milliliters: waterMilliliters) }
}
```

**New file `Sources/Services/Mirror.swift`**

```swift
import SwiftData
import SwiftUI

/// Sends what the app saves. SwiftData says just before each save what is new, changed or deleted, so the screens
/// do not have to know about the database. A new model only needs `Mirrored`, in `Rows.swift`.
final class Mirror: NSObject {
    /// Off while "Delete all my data" empties the phone: the database has deleted everything already.
    static var isOn = true

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(willSave), name: ModelContext.willSave, object: nil)
    }

    @objc private func willSave(_ notification: Notification) {
        guard Self.isOn, let context = notification.object as? ModelContext else { return }
        for model in context.insertedModelsArray {
            if model is MealEntry { Analytics.track("meal_added") }
            if model is WeightEntry { Analytics.track("weight_added") }
        }
        for case let model as any Mirrored in context.insertedModelsArray + context.changedModelsArray { send(model) }
        for case let model as any Mirrored in context.deletedModelsArray { remove(model) }
    }

    /// The values are read now, because the model may be gone before its turn.
    private func send<Model: Mirrored>(_ model: Model) {
        let row = model.row
        Backend.later { try await Backend.save(row, in: Model.table, key: Model.key) }
    }

    private func remove<Model: Mirrored>(_ model: Model) {
        let match = model.match
        Backend.later { try await Backend.delete(from: Model.table, matching: match) }
    }
}

/// Sends the answers and the settings when the first start is done, each time one of them changes, and at every start.
struct ProfileKeeper: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences

    var body: some View {
        Color.clear.onChange(of: model.onboardingDone ? ProfileRow(model, preferences) : nil, initial: true) { _, row in
            // "Delete all my data" puts the settings back one moment before the answers. That moment must not send a profile.
            guard let row, Mirror.isOn, model.onboardingDone else { return }
            Backend.later { try await Backend.save(row, in: "profiles", key: "user_id") }
        }
    }
}
```

**Change `Sources/App/LeanHoursApp.swift`**

```diff
--- a/Sources/App/LeanHoursApp.swift
+++ b/Sources/App/LeanHoursApp.swift
@@ -10,4 +10,5 @@ struct LeanHoursApp: App {
     private let container: ModelContainer
     private let reminderAnswer: ReminderAnswer
+    private let mirror = Mirror()
 
     init() {
@@ -31,5 +32,10 @@ struct LeanHoursApp: App {
                 .environment(log)
                 .environment(store)
+                .background { ProfileKeeper().environment(model).environment(preferences) }
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(container)
```

**Change `Sources/Data/Fast.swift`**

```diff
--- a/Sources/Data/Fast.swift
+++ b/Sources/Data/Fast.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class Fast {
+    /// The id of this row in the database.
+    var remoteID = UUID()
     /// The plan's id, e.g. "16:8".
     var protocolID: String
```

**Change `Sources/Data/MealEntry.swift`**

```diff
--- a/Sources/Data/MealEntry.swift
+++ b/Sources/Data/MealEntry.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class MealEntry {
+    /// The id of this row in the database.
+    var remoteID = UUID()
     var date: Date
     /// `MealSlot` raw value.
```

**Change `Sources/Data/WeightEntry.swift`**

```diff
--- a/Sources/Data/WeightEntry.swift
+++ b/Sources/Data/WeightEntry.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class WeightEntry {
+    /// The id of this row in the database.
+    var remoteID = UUID()
     var date: Date
     var kilograms: Double
```

**Change `Sources/Features/Fasting/ReminderAnswer.swift`**

```diff
--- a/Sources/Features/Fasting/ReminderAnswer.swift
+++ b/Sources/Features/Fasting/ReminderAnswer.swift
@@ -20,8 +20,10 @@ final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
         switch response.actionIdentifier {
         case Reminders.lightAction:
+            Analytics.track("reminder_used", ["action": "light"])
             log.light(preferences.plan, context: context)
             preferences.hasStartedFast = true
         case Reminders.endAction:
             guard let fast = FastLog.running(in: context) else { return }
+            Analytics.track("reminder_used", ["action": "end"])
             log.blowOut(fast, context: context)
         default: return
@@ -29,4 +31,5 @@ final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
         let active = FastLog.running(in: context)
         await Reminders.sync(preferences.reminders, goal: active?.goalDate, goalHours: active?.goalHours ?? 0)
+        await Backend.settled()
     }
```

**Change `Sources/Features/Me/MeView.swift`**

```diff
--- a/Sources/Features/Me/MeView.swift
+++ b/Sources/Features/Me/MeView.swift
@@ -74,5 +74,5 @@ struct MeView: View {
             }
             #endif
-            Text("\(AppConfig.name) \(AppConfig.version) (\(AppConfig.build)). \(CareConfig.always) Everything stays on this phone.")
+            Text("\(AppConfig.name) \(AppConfig.version) (\(AppConfig.build)). \(CareConfig.always) Your answers about health stay on this phone.")
                 .font(Theme.Typeface.small).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
         }
@@ -83,7 +83,7 @@ struct MeView: View {
         }
         .confirmationDialog("Delete all your data?", isPresented: $asksDelete, titleVisibility: .visible) {
-            Button("Delete everything", role: .destructive) { startAgain(keepsPro: true) }
+            Button("Delete everything", role: .destructive, action: deleteEverywhere)
         } message: {
-            Text("All fasts, meals, weights, water and answers go from this phone. This can't be undone. Pro stays with your App Store account.")
+            Text("All fasts, meals, weights, water and answers go from this phone and from our server. This can't be undone. Pro stays with your App Store account.")
         }
         .noticeAlert($notice)
@@ -110,5 +110,19 @@ struct MeView: View {
     }
 
+    /// The copy in the database goes first. If that fails nothing is gone yet, and the person is told.
+    private func deleteEverywhere() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                startAgain(keepsPro: true)
+            } catch {
+                notice = Notice(title: "Nothing is deleted yet", message: "Your copy on our server could not be reached. Check that you are online and try again.")
+            }
+        }
+    }
+
     private func startAgain(keepsPro: Bool) {
+        Mirror.isOn = false
+        defer { Mirror.isOn = true }
         do {
             try context.delete(model: Fast.self)
```

**Change `Sources/Features/Me/BodyView.swift`**

```diff
--- a/Sources/Features/Me/BodyView.swift
+++ b/Sources/Features/Me/BodyView.swift
@@ -8,5 +8,5 @@ struct BodyView: View {
 
     var body: some View {
-        SheetPage(title: "About your body", note: "For the number in the kitchen and your weight goal. It stays on this phone.") {
+        SheetPage(title: "About your body", note: "For the number in the kitchen and your weight goal.") {
             BodyForm()
         } foot: {
```

**Change `Sources/Features/FirstStart/OnboardingView.swift`**

```diff
--- a/Sources/Features/FirstStart/OnboardingView.swift
+++ b/Sources/Features/FirstStart/OnboardingView.swift
@@ -80,5 +85,5 @@ struct OnboardingView: View {
             }
         case .body:
-            QuestionPage(title: "About your body", note: "For the energy of a day and your weight. It stays on this phone.", onBack: back) {
+            QuestionPage(title: "About your body", note: "For the energy of a day and your weight.", onBack: back) {
                 BodyForm()
                 QuietButton(title: "Not now", action: skipBody).frame(maxWidth: .infinity)
```

`Mirror`, `LeanHoursApp` and `ReminderAnswer` also send an event here; step 4 lists them all.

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

In this app that button is "Delete all my data" on Me, and the change above does it: first the database, then the phone. If the database cannot be reached, nothing is deleted and the app says so.
After it the app is at its first start. The next first start makes a new user.

**Check:** finish the first start: `profiles` has one row. Light the candle: `fasts` has a row without `ended_at`. Blow it out: the same row has an end. Drink a glass: `water_days` has a row. Delete the fast on the shelf: its row is gone.
Tap "Delete all my data": all your rows are gone, and the user too.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The first start, step by step

There are 10 pages in `FirstStep.swift`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answer that is sent | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | "One candle for every fast", start page | | |
| 2 | `last_bite` | "When is your last bite, most evenings?" | only `given` | `last_bite` |
| 3 | `first_bite` | "And your first bite the next day?" | only `given` | `first_bite` |
| 4 | `experience` | "Have you fasted before?" | `curious`, `notForMe`, `likes` | `experience` |
| 5 | `care` | "Is one of these true for you?", the question about health | only `given` | **never** |
| 6 | `keeps` | "What else do you want to write down?" | `meals`, `weight`, `meals,weight`, `nothing` | `keeps_meals`, `keeps_weight` |
| 7 | `body` | "About your body". Only after a yes in step 6 | `given`, `skipped` | `uses_metric`, `height_cm`, `activity`. The weight goes to `weight_entries`. **Never** the birthday, the sex and the goal |
| 8 | `name` | "What is your name?" It can stay empty | only `given` | `name` |
| 9 | `candle` | The first candle, which the person can cut to another length | | `fasting_hours` |
| 10 | `reminders` | "Shall Pip remind you?" | sends `reminder_set` | `goal_alert`, `start_reminder` |

- Step 7 is skipped by everybody who writes down nothing. Leave it out of the funnel, or make a second one.
- Going back sends a step again. Mixpanel's funnel counts each person once.
- To drop a page, take it out of `FirstStep.swift`. The numbers of the pages after it then change, so build your reports with `step_id`.
- After step 10 comes the paywall. **People who must ask a doctor first do not get it.** So look at totals: do not make a list of the people who finished and have no `paywall_viewed`.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `LeanHoursApp.swift` | |
| `onboarding_started` | Step 1 shows, also after "Delete all my data" | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A page shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | "Continue" under a question, or "Not now" | `OnboardingView.trackAnswer()` | `step`, `question`, `answer` |
| `reminder_set` | The last page is done | `OnboardingView.finish()` | `on` (true when one of the two is on) |
| `onboarding_completed` | The last page is done | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts, if you add one | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `code_used` | A right code is typed | `CodeView.swift` | `code` |
| `fast_started` | A candle is lit and saved. **The main action of this app** | `FastLog.light()` | |
| `fast_finished` | It is blown out, or a meal ended it | `FastLog.blowOut()` | `reached` (true when the candle burned down) |
| `fast_added` | A fast from before is added on the shelf | `FastLog.write()` | |
| `reminder_used` | The button in a reminder. `fast_started` or `fast_finished` comes with it | `ReminderAnswer.swift` | `action`: `light` or `end` |
| `water_added` | A glass is added | `WaterLog.add()` | |
| `meal_added` | A meal is saved for the first time | `Mirror.swift` | |
| `weight_added` | A weight is saved, also the first one of the first start | `Mirror.swift` | |
| `recipe_opened` | A recipe opens | `RecipeView.swift` | `recipe` |

**Never send to Mixpanel:** the name, the times, the length of a candle, how a fast felt, what somebody ate, the weight, and above all the question about health.

**Superwall gets no word about the person.** Only the title, the line, the picture and the id of what was tapped, and whether they have a code.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/Features/FirstStart/FirstStep.swift`**

```diff
--- a/Sources/Features/FirstStart/FirstStep.swift
+++ b/Sources/Features/FirstStart/FirstStep.swift
@@ -12,4 +12,20 @@ enum FirstStep: Int, CaseIterable {
     var showsTable: Bool { self == .welcome || self == .candle }
 
+    /// The name of the page in Mixpanel. It stays the same when you change the order or the words.
+    var analyticsID: String {
+        switch self {
+        case .welcome: "welcome"
+        case .lastBite: "last_bite"
+        case .firstBite: "first_bite"
+        case .experience: "experience"
+        case .care: "care"
+        case .keeps: "keeps"
+        case .body: "body"
+        case .name: "name"
+        case .candle: "candle"
+        case .reminders: "reminders"
+        }
+    }
+
     /// How thick the candle is when this page is open.
     var depth: Double {
```

**Change `Sources/Features/FirstStart/OnboardingView.swift`**

```diff
--- a/Sources/Features/FirstStart/OnboardingView.swift
+++ b/Sources/Features/FirstStart/OnboardingView.swift
@@ -41,5 +41,10 @@ struct OnboardingView: View {
         .frame(maxWidth: .infinity, maxHeight: .infinity)
         .sensoryFeedback(.impact(weight: .light), trigger: step)
-        .onAppear { candle.welcome() }
+        .onAppear {
+            candle.welcome()
+            Analytics.track("onboarding_started")
+            trackStep()
+        }
+        .onChange(of: step) { trackStep() }
     }
 
@@ -118,4 +123,5 @@ struct OnboardingView: View {
         guard canGoOn, let place = steps.firstIndex(of: step) else { return }
         store()
+        trackAnswer()
         guard place + 1 < steps.count else { return finish() }
         turn(to: steps[place + 1], forward: true)
@@ -161,8 +167,28 @@ struct OnboardingView: View {
     private func skipBody() {
         for key in [Profile.Key.height, Profile.Key.weight, Profile.Key.birthday, Profile.Key.target] { model.setAnswer(nil, for: key) }
+        trackAnswer(skipped: true)
         turn(to: .name, forward: true)
     }
 
+    private func trackStep() {
+        Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": step.analyticsID])
+    }
+
+    /// What someone wants to write down, and if they fasted before, is sent. The times, the body, the name and the question about
+    /// health are private: only that the page was answered.
+    private func trackAnswer(skipped: Bool = false) {
+        let answer: String
+        switch step {
+        case .welcome, .candle, .reminders: return
+        case .experience: answer = model.answers[Profile.Key.experience] ?? ""
+        case .keeps: answer = model.answers[Profile.Key.keeps].flatMap { $0.isEmpty ? nil : $0 } ?? "nothing"
+        default: answer = skipped ? "skipped" : "given"
+        }
+        Analytics.track("question_answered", ["step": step.rawValue + 1, "question": step.analyticsID, "answer": answer])
+    }
+
     private func finish() {
+        Analytics.track("reminder_set", ["on": preferences.endAlert || preferences.startReminder])
+        Analytics.track("onboarding_completed")
         // The birthday can have changed what is allowed.
         preferences.protocolID = plan.fastHours <= model.profile.longestHours ? plan.id : FastingProtocol.nearest(to: 12, upTo: model.profile.longestHours).id
```

**Change `Sources/Features/Fasting/FastLog.swift`**

```diff
--- a/Sources/Features/Fasting/FastLog.swift
+++ b/Sources/Features/Fasting/FastLog.swift
@@ -17,5 +17,7 @@ final class FastLog {
         let fast = Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: start)
         context.insert(fast)
-        return save(context) ? fast : nil
+        guard save(context) else { return nil }
+        Analytics.track("fast_started")
+        return fast
     }
 
@@ -23,5 +25,7 @@ final class FastLog {
     func blowOut(_ fast: Fast, at end: Date = .now, context: ModelContext) -> Bool {
         fast.endedAt = max(end, fast.startedAt.addingTimeInterval(1))
-        return save(context)
+        guard save(context) else { return false }
+        Analytics.track("fast_finished", ["reached": fast.isGoalReached(at: .now)])
+        return true
     }
 
@@ -58,5 +62,7 @@ final class FastLog {
         target.endedAt = draft.endedAt
         target.mood = draft.mood
-        return save(context)
+        guard save(context) else { return false }
+        if fast == nil { Analytics.track("fast_added") }
+        return true
     }
```

**Change `Sources/Features/Water/WaterLog.swift`**

```diff
--- a/Sources/Features/Water/WaterLog.swift
+++ b/Sources/Features/Water/WaterLog.swift
@@ -10,4 +10,5 @@ enum WaterLog {
         let log = entry(for: day, in: context)
         set(log.waterMilliliters + milliliters, on: day, context: context)
+        if milliliters > 0 { Analytics.track("water_added") }
     }
```

**Change `Sources/Features/Kitchen/RecipeView.swift`**

```diff
--- a/Sources/Features/Kitchen/RecipeView.swift
+++ b/Sources/Features/Kitchen/RecipeView.swift
@@ -37,4 +37,5 @@ struct RecipeView: View {
             MainButton(title: "I ate this", action: eat)
         }
+        .onAppear { Analytics.track("recipe_opened", ["recipe": recipe.id]) }
     }
```

**Change `Sources/Features/Me/CodeView.swift`**

```diff
--- a/Sources/Features/Me/CodeView.swift
+++ b/Sources/Features/Me/CodeView.swift
@@ -38,4 +38,5 @@ struct CodeView: View {
         guard PaywallConfig.codes.contains(clean) else { return isWrong = true }
         model.redeemedCode = clean
+        Analytics.track("code_used", ["code": clean])
         isTyping = false
         navigator.askPrice(.general)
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `fast_started`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete everything from `private var page` down in `PlansView.swift`, and let its `body` show `DashboardPaywall` every time. Keep `plans`, `offer` and `codes` in `PaywallConfig.swift`: the code sheet and the store still read them. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
