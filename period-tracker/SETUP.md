# Make Petalday yours: accounts, database, events and paywall

Petalday runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Petalday -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Weekly | `pro_weekly` | subscription | 1 week | none | $2.99 | `$rc_weekly` |

Put both in one subscription group. The free trial is an *introductory offer* of the yearly product. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the price page is drawn by `PlansView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app. Free without paying: the flower, the calendar, the herbarium, the reminders, writing a day, the short reads, and the routine against cramps.
Locked: the other routines, and the page for the doctor. Do not lock the dates or what people wrote: it is about their own body, and App Review and the reviews in the store look at that.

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
| `onboarding_complete` | After the first start | `DashboardPaywall.swift`, when `AppModel.stage` is the paywall |
| `locked_content` | A locked routine, the page for the doctor, and "Pro" on Me | `DashboardPaywall.swift`, after `Navigator.askPrice` |

The app sends four words with each placement: `title` and `message` name the thing that was tapped, `reason` is its id (`PaywallReason.swift`), and `picture` is `flower`, `poses` or `doctor`. The paywall follows them. You can also
use `reason` in an audience of the campaign, for example to show another paywall to people who tap `report`.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = F07C9A
 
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
   Petalday:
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

/// The only file that talks to Mixpanel. Without a token nothing is sent, so the app runs as before. An event never says
/// anything about a body: no dates, no symptoms, no pregnancy.
enum Analytics {
    /// True for people under 16. Then nothing is sent.
    static var isOff = false

    /// Made at the first event, so it is ready however early that event comes.
    private static let mixpanel: MixpanelInstance? = {
        let token = (Bundle.main.object(forInfoDictionaryKey: "MixpanelToken") as? String ?? "").trimmingCharacters(in: .whitespaces)
        guard !token.isEmpty else { return nil }
        // A project in the EU or India also needs its server: MixpanelOptions(token: token, serverURL: "https://api-eu.mixpanel.com")
        let instance = Mixpanel.initialize(options: MixpanelOptions(token: token, trackAutomaticEvents: false))
        instance.useIPAddressForGeoLocation = false
        #if DEBUG
        instance.registerSuperProperties(["debug": true])
        #endif
        return instance
    }()

    static func track(_ event: String, _ properties: [String: any MixpanelType] = [:]) {
        guard !isOff else { return }
        mixpanel?.track(event: event, properties: properties)
    }

    /// Something was written down or marked. Sent for the first time on a day only, and it does not say what it was.
    static func wrote(today: Day = Day(at: .now)) {
        guard UserDefaults.standard.integer(forKey: wroteKey) != today.number else { return }
        UserDefaults.standard.set(today.number, forKey: wroteKey)
        track("day_written")
    }

    /// The last day on which it was sent.
    private static let wroteKey = "events.wrote"

    /// After "Delete everything" the phone counts as a new one.
    static func forget() {
        UserDefaults.standard.removeObject(forKey: wroteKey)
        mixpanel?.reset()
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
    let reason: PaywallReason
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    /// Kept as it was when the page opened: a purchase changes the stage while the page is still there.
    @State private var placement: String?
    @State private var attempt = 0

    /// What the page needs to name the thing that was tapped. Nothing about the person is sent.
    private var params: [String: Any] {
        let picture = switch reason {
        case .general: "flower"
        case .routine: "poses"
        case .report: "doctor"
        }
        return ["title": reason.title, "message": reason.text, "reason": reason.rawValue, "picture": picture]
    }

    var body: some View {
        ZStack {
            Theme.page
            ProgressView()
            if let placement {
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
        .onAppear { placement = placement ?? (model.stage == .paywall ? "onboarding_complete" : "locked_content") }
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
 
-/// What Pro adds and what it costs. It can always be closed.
+/// What Pro adds and what it costs. It can always be closed. With a Superwall key the paywall from the Superwall dashboard
+/// is shown instead.
 struct PlansView: View {
     let reason: PaywallReason
@@ -15,5 +16,5 @@ struct PlansView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose).safeAreaPadding(.top, screen.safeTop).background(Theme.page)
+            DashboardPaywall(reason: reason, onClose: onClose)
         } else {
             page
```

**Change `Sources/Purchases/PurchaseServiceFactory.swift`**

```diff
--- a/Sources/Purchases/PurchaseServiceFactory.swift
+++ b/Sources/Purchases/PurchaseServiceFactory.swift
@@ -2,14 +2,10 @@ import Foundation
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked. Without a key a
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`. Without a key a
     /// test build buys from the mock, and a release build sells nothing.
     static func make() -> any PurchaseService {
-        let key = (Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? "")
+        let key = (Bundle.main.object(forInfoDictionaryKey: "SuperwallAPIKey") as? String ?? "")
             .trimmingCharacters(in: .whitespaces)
-        #if canImport(RevenueCat)
-        if !key.isEmpty {
-            return RevenueCatPurchaseService(apiKey: key)
-        }
-        #endif
+        if !key.isEmpty { return SuperwallPurchaseService(apiKey: key) }
         #if DEBUG
         return MockPurchaseService()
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
@@ -2,10 +2,5 @@ import Foundation
 
 /// The plans and what Pro adds. Prices here are only for the practice purchase; real prices come from the store.
-///
-/// RevenueCat: entitlement `pro`; in the default offering the packages `$rc_annual` and `$rc_weekly`.
 enum PaywallConfig {
-    /// `.custom` shows the built-in page even with a RevenueCat key; `.revenueCat` shows the one designed in the
-    /// RevenueCat dashboard when a key is set.
-    static let style: PaywallStyle = .custom
     static let plans: [PlanConfig] = [
         PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift` and `Sources/Config/PaywallStyle.swift`.

- In the practice paywall the three sheets of the herbarium turn by themselves, and the first one is the person's own flower. The Superwall page cannot know that flower, so it shows one picture: the sheet that fits what was tapped.
- A build for the App Store without a key sells nothing (`NoPurchaseService.swift`). So a forgotten key never gives Pro away.

**Check:** the app builds, and after the first start your Superwall paywall shows with "More with Pro". Close it and tap a routine with a lock: now it says "All routines with Posy" and shows the poses. Tap "For your doctor" in the herbarium: now it shows that page.

## 3. Supabase: your database

Petalday keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Read this first: these rows are about a person's body

Periods, a pregnancy, symptoms and notes are some of the most private things a phone can hold. Many countries have stricter rules for them, and authorities have fined period apps that passed them on.
So this guide works in another way than most: **the copy is off. Nothing goes to your database until the person turns it on** under Me, where the switch says what is in it.

- Keep the switch off by default, and do not ask for it in the first start as if it was needed. A period tracker that keeps its promise is a good reason to choose it.
- **Three things never leave the phone**, also with the copy on: the sex life, the question about the pill and other hormones, and the year of birth.
- **Under 16 there is no copy** and no events either. The app knows it from the year of birth, if the person said it. Some countries have another age: change it in `AppModel.isChild()`.
- Name all of it in your privacy policy and in App Store Connect › App Privacy, under *Health & Fitness* and *Sensitive Info*, before you send the first row. Never use it for ads, and never give it to anybody.
- Look at the tables in the dashboard as little as you can: the rules keep other users out, but the owner of the project can read every row.
- You do not need this step at all. Without the Supabase keys the switch is not there, and the app is complete.

### Promises to change first

The app tells people that their data stays on the phone. From the first row you send, that is not true any more. Change these words **in the same version** that connects Supabase,
together with your privacy policy and App Store Connect › App Privacy. Or leave that data out of Supabase, and keep the promise.

With the copy off, most of the words stay true. The changes below take care of the others.

| File | What it says now |
|---|---|
| `OnboardingView.swift` | "It all stays on this phone. There is no account." The change in step 4 makes it "Your days stay on this phone.", because Mixpanel then gets events. It **stays true** until somebody turns on the copy. |
| `MeView.swift` | "Your days stay on this phone", beside Privacy. The change below makes it "A copy of your days is on our server" while the copy is on. |
| `MeView.swift` | "Your days, answers and settings leave this phone." The change below says that the copy on your server goes too. |

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The goal, the answers and the settings of one person | `user_id` | `AppModel` | When the copy is turned on, when one of them changes, and at each start | with the user |
| `days` | One day that has something on it | `user_id,day` | `DayLog` | When the copy is turned on, with each save, and at each start | When the day is emptied |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the pages.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it. `CopyKeeper`, in the same file, does this for the answers and the settings.
- A day is the day on the wall (`Day.swift`), not a moment. In the table it is a `date`, so it never moves with the time zone.
- A day on which only the sex life is written is not sent: an empty row would say what it was.
- What could not be sent, because there was no connection, goes up at the next start: all days are sent again then. Days that were emptied are remembered until the database has deleted them.
- Weight is always in kilograms and temperature in Celsius, also for a person who sees pounds and Fahrenheit.
- Cycles, averages, likely days and the flower are not saved. The app works them out from the days (`CycleBook.swift`).
- Turning the copy off deletes the user and all rows. Turning it on again starts with an empty place. If the server cannot be reached, the switch goes back and the app says why.
- The app does not read the tables. To bring the days to a new phone, add Sign in with Apple (see below) and read them one time when the new phone is empty. Until you have that, do not promise people a backup.
- "Load sample days" on Me saves many days, and with the copy on they go to your database. It is only in debug builds.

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

    /// The signed-in user, made without a form when somebody turns on the copy. iOS keeps the session in the keychain.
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
        guard let client, client.auth.currentUser != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// Does the work after all earlier work, one after the other. A day that is written
    /// and emptied at once then never stays behind in the database.
    static func later(_ work: @escaping () async throws -> Void) {
        guard client != nil else { return }
        let earlier = last
        last = Task {
            await earlier?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

    /// The copy goes: the user, and with it every row. Waits for rows that are still on their way.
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
///
/// Not here: the sex life, the question about hormones and the year of birth. The app uses them on the phone only.
nonisolated struct ProfileRow: Encodable, Equatable, Sendable {
    let goal: String
    let is_regular: OrNull<String>
    let usual_symptoms: [String]
    let period_length, cycle_length: Int
    let running_since: OrNull<String>
    let shows_fertile, is_metric, shows_posy: Bool
    let sky, appearance: String
    let period_reminder, fertile_reminder, daily_reminder, quiet_reminders: Bool
    let reminder_lead_days, reminder_hour: Int
}

extension ProfileRow {
    @MainActor init(_ model: AppModel) {
        self.init(
            goal: model.goal.rawValue, is_regular: OrNull(model.answer(AnswerKey.regular)), usual_symptoms: model.usualSymptoms,
            period_length: model.periodLength, cycle_length: model.cycleLength, running_since: OrNull(model.runningStart?.dashed),
            shows_fertile: model.showsFertility, is_metric: model.isMetric, shows_posy: model.showsPosy,
            sky: model.homeTheme.rawValue, appearance: model.appearance.rawValue,
            period_reminder: model.periodReminder, fertile_reminder: model.fertileReminder, daily_reminder: model.dailyLogReminder, quiet_reminders: model.quietReminders,
            reminder_lead_days: model.periodLeadDays, reminder_hour: model.reminderHour
        )
    }
}

nonisolated struct DayRow: Encodable, Sendable {
    let day: String
    let is_period: Bool
    let flow: Int
    let symptoms: [String: Int]
    let moods, routines: [String]
    let note: String
    let water_glasses: Int
    let weight_kg, temperature_c: OrNull<Double>
}

extension DayLog {
    /// Nil when there is nothing to send: an empty row would say that only the sex life was written.
    var row: DayRow? {
        guard isPeriod || flow > 0 || !symptoms.isEmpty || !moods.isEmpty || !workouts.isEmpty || !note.isEmpty || waterGlasses > 0 || weightKg != nil || temperatureC != nil else { return nil }
        return DayRow(
            day: date.dashed, is_period: isPeriod, flow: flow, symptoms: Dictionary(symptoms.map { ($0.id, $0.level) }) { $1 },
            moods: moods, routines: workouts, note: note, water_glasses: waterGlasses, weight_kg: OrNull(weightKg), temperature_c: OrNull(temperatureC)
        )
    }
}

nonisolated extension Day {
    /// "2027-01-02", as the database writes a date.
    var dashed: String {
        let p = parts
        return String(format: "%04d-%02d-%02d", p.year, p.month, p.day)
    }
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
```

**New file `Sources/Services/Mirror.swift`**

```swift
import SwiftData
import SwiftUI

/// Sends the days while the person keeps a copy. SwiftData says just before each save what is new, changed or deleted, so the
/// pages do not have to know about the database.
final class Mirror: NSObject {
    private let model: AppModel

    init(model: AppModel) {
        self.model = model
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(willSave), name: ModelContext.willSave, object: nil)
    }

    @objc private func willSave(_ notification: Notification) {
        guard model.sendsCopy(today: Day(at: .now)), let context = notification.object as? ModelContext else { return }
        // The values are read now, because the log may be gone before its turn.
        for case let log as DayLog in context.insertedModelsArray + context.changedModelsArray {
            if let row = log.row { Self.send([row]) } else { Self.remove(log.date.dashed) }
        }
        for case let log as DayLog in context.deletedModelsArray { Self.remove(log.date.dashed) }
    }

    /// Everything at once: when the copy is turned on, and at each start, so that what could not be sent goes up too.
    static func sendAll(from context: ModelContext) {
        let rows = DayLogs.all(in: context).compactMap(\.row)
        for day in sent.subtracting(rows.map(\.day)) { remove(day) }
        if !rows.isEmpty { send(rows) }
    }

    private static func send(_ rows: [DayRow]) {
        let days = rows.map(\.day)
        sent.formUnion(days)
        Backend.later {
            // Again, because an earlier delete of the same day may have run in between.
            sent.formUnion(days)
            try await Backend.save(rows, in: "days", key: "user_id,day")
        }
    }

    /// A day that leaves the phone leaves the database. A day that never went there is not named to it either.
    private static func remove(_ day: String) {
        guard sent.contains(day) else { return }
        Backend.later {
            try await Backend.delete(from: "days", matching: ["day": day])
            sent.remove(day)
        }
    }

    /// The days that the database can have. A day stays here until the database has deleted it.
    static var sent: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "copy.sent") ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "copy.sent") }
    }
}

extension AppModel {
    /// Under 16 nothing leaves the phone.
    func sendsCopy(today: Day) -> Bool { keepsCopy && onboardingDone && !isChild(today) }
}

/// Lies behind the pages. Sends all days at the start, and the answers and settings each time one of them changes.
struct CopyKeeper: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    var body: some View {
        let today = Day(at: .now), isOn = model.sendsCopy(today: today), isChild = model.isChild(today)
        Color.clear
            .onChange(of: isOn, initial: true) { if isOn { Mirror.sendAll(from: context) } }
            .onChange(of: isOn ? ProfileRow(model) : nil, initial: true) { _, row in
                guard let row else { return }
                Backend.later { try await Backend.save(row, in: "profiles", key: "user_id") }
            }
            .onChange(of: isChild, initial: true) {
                Analytics.isOff = isChild
                // Somebody who corrects the year of birth. Without a connection it is tried again at the next start.
                guard isChild, model.keepsCopy else { return }
                Task {
                    guard (try? await Backend.deleteAccount()) != nil else { return }
                    model.keepsCopy = false
                }
            }
    }
}
```

**New file `Sources/Features/Me/CopyCard.swift`**

```swift
import SwiftUI

/// Asks for the copy in the database and says what is in it. Without Supabase keys, and for people under 16, it is not there.
struct CopyCard: View {
    let canKeep: Bool
    @Binding var notice: Notice?
    @Environment(AppModel.self) private var model
    @State private var isWorking = false

    var body: some View {
        if canKeep, Backend.client != nil {
            RowCard {
                Toggle(isOn: Binding { model.keepsCopy } set: { change(to: $0) }) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Keep a copy on our server").font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text("Your days, notes, goal and settings. Never your sex life, hormones or year of birth. Turn it off and the copy is deleted.")
                            .font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                    }
                }
                .disabled(isWorking)
                .padding(.vertical, Theme.Spacing.sm)
            }
        }
    }

    /// Both ways start with an empty place: a copy from before, on a phone that had the app already, goes too.
    private func change(to isOn: Bool) {
        isWorking = true
        // Off counts at once, so nothing new is sent while the old copy goes.
        model.keepsCopy = false
        Task {
            defer { isWorking = false }
            do {
                try await Backend.deleteAccount()
                if isOn {
                    // The user is made now, so that the switch only stays on when the server has answered.
                    _ = try await Backend.userID()
                    Mirror.sent = []
                    model.keepsCopy = true
                }
            } catch {
                model.keepsCopy = !isOn
                notice = Notice(title: isOn ? "The copy is not on yet" : "The copy is still there", message: "Our server could not be reached. Check that you are online, then try again.")
            }
        }
    }
}
```

**Change `Sources/State/AppModel.swift`**

```diff
--- a/Sources/State/AppModel.swift
+++ b/Sources/State/AppModel.swift
@@ -38,4 +38,7 @@ final class AppModel {
     var quietReminders: Bool { didSet { defaults.set(quietReminders, forKey: Keys.quietReminders) } }
 
+    /// The person asked for a copy of the days on our server. Off until they turn it on.
+    var keepsCopy: Bool { didSet { defaults.set(keepsCopy, forKey: Keys.keepsCopy) } }
+
     /// The last day on which the flower was seen. On a later day its new petals unfold.
     var seenDay: Day? { didSet { defaults.set(seenDay?.number, forKey: Keys.seenDay) } }
@@ -68,4 +71,5 @@ final class AppModel {
         reminderHour = defaults.object(forKey: Keys.reminderHour) as? Int ?? Usual.reminderHour
         quietReminders = defaults.object(forKey: Keys.quietReminders) as? Bool ?? true
+        keepsCopy = defaults.bool(forKey: Keys.keepsCopy)
         seenDay = (defaults.object(forKey: Keys.seenDay) as? Int).map(Day.init(number:))
     }
@@ -118,4 +122,5 @@ final class AppModel {
         reminderHour = Usual.reminderHour
         quietReminders = true
+        keepsCopy = false
         seenDay = nil
         paywallDismissed = false
@@ -153,4 +158,5 @@ final class AppModel {
         static let reminderHour = "reminder.hour"
         static let quietReminders = "reminder.quiet"
+        static let keepsCopy = "app.keepsCopy"
         static let seenDay = "flower.seenDay"
         /// The saved days are noon GMT, see `DayStamps`.
@@ -158,5 +164,5 @@ final class AppModel {
         static let all = [onboardingDone, paywallDismissed, answers, entitled, appearance, goal, birthYear, periodLength, cycleLength, runningStart,
                           homeTheme, posy, showsFertility, showsOvulation, isMetric, periodReminder, periodLeadDays, fertileReminder,
-                          dailyLogReminder, reminderHour, quietReminders, seenDay]
+                          dailyLogReminder, reminderHour, quietReminders, keepsCopy, seenDay]
     }
 }
```

**Change `Sources/App/PetaldayApp.swift`**

```diff
--- a/Sources/App/PetaldayApp.swift
+++ b/Sources/App/PetaldayApp.swift
@@ -8,4 +8,5 @@ struct PetaldayApp: App {
     private let container: ModelContainer
     private let banner = ReminderBanner()
+    private let mirror: Mirror
 
     init() {
@@ -17,4 +18,6 @@ struct PetaldayApp: App {
         }
         DayStamps.moveIfNeeded(in: container.mainContext, model: model)
+        mirror = Mirror(model: model)
+        Analytics.isOff = model.isChild(Day(at: .now))
         _model = State(initialValue: model)
         banner.install()
@@ -26,5 +29,7 @@ struct PetaldayApp: App {
                 .environment(model)
                 .environment(store)
+                .background { CopyKeeper().environment(model) }
                 .task { await store.start(model: model) }
+                .task { Analytics.track("app_opened") }
         }
         .modelContainer(container)
```

**Change `Sources/Features/Me/MeView.swift`**

```diff
--- a/Sources/Features/Me/MeView.swift
+++ b/Sources/Features/Me/MeView.swift
@@ -50,6 +50,7 @@ struct MeView: View {
                 row("doc.text", "Terms of use", opens: "arrow.up.right") { openURL(AppConfig.termsURL) }
                 RowLine(inset: 40)
-                row("hand.raised", "Privacy", note: "Your days stay on this phone", opens: "arrow.up.right") { openURL(AppConfig.privacyURL) }
+                row("hand.raised", "Privacy", note: model.keepsCopy ? "A copy of your days is on our server" : "Your days stay on this phone", opens: "arrow.up.right") { openURL(AppConfig.privacyURL) }
             }
+            CopyCard(canKeep: !model.isChild(diary.today), notice: $notice)
             RowCard {
                 Button { isDeleting = true } label: { SettingRow(symbol: "trash", title: "Delete everything", note: "Every day, answer and setting", color: Theme.danger) { EmptyView() } }.buttonStyle(SinkStyle())
@@ -66,6 +67,6 @@ struct MeView: View {
         .noticeAlert($notice)
         .confirmationDialog("Delete everything?", isPresented: $isDeleting, titleVisibility: .visible) {
-            Button("Delete everything", role: .destructive) { wipe(keepingSubscription: true) }
-        } message: { Text("Your days, answers and settings leave this phone. Nobody can bring them back. A subscription goes on; you end it in the App Store.") }
+            Button("Delete everything", role: .destructive, action: deleteEverywhere)
+        } message: { Text("Your days, answers and settings leave this phone, and the copy on our server if you have one. Nobody can bring them back. A subscription goes on; you end it in the App Store.") }
     }
 
@@ -83,4 +84,17 @@ struct MeView: View {
     }
 
+    /// The copy goes first. If that fails nothing is gone yet, and the person is told.
+    private func deleteEverywhere() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+                Analytics.forget()
+                wipe(keepingSubscription: true)
+            } catch {
+                notice = Notice(title: "Nothing is deleted yet", message: "The copy on our server could not be reached. Check that you are online, then try again.")
+            }
+        }
+    }
+
     private func wipe(keepingSubscription: Bool) {
         Reminders.cancelAll()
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

In this app that button is "Delete everything" on Me, and the change above does it: first the database, then the phone. If the database cannot be reached, nothing is deleted and the app says so.

**Check:** finish the first start and write a day: both tables are still empty. Turn on "Keep a copy on our server" under Me: `profiles` has one row and `days` one for each written day. Write a feeling: the row of today changes.
Take it away again on a day that has nothing else: its row is gone. Write something under "Sex": nothing changes. Turn the copy off: all your rows are gone, and the user too.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### What an event may say here

An event goes to another company. So in this app it says **that** something happened and never **what**: no dates, no symptoms, no goal, no pregnancy.

- Which page was *left out* is an answer too: in a pregnancy the app does not ask about the cycle. That is why the four pages about the cycle send nothing.
- `day_written` is the same event for a period, a feeling or a glass of water, and it comes one time a day.
- The events are not tied to the user in Supabase. Do not add `identify`: together the two would say who it is.
- The place is not worked out from the address of the phone (`useIPAddressForGeoLocation` is off).
- In the EU and some other countries you have to ask before you send events at all. Then set `Analytics.isOff` until the answer is yes.

### The first start, step by step

There are 10 pages in `FirstStep.swift`. The six that everybody sees send `onboarding_step_viewed`.

| Step | `step_id` | What it asks | Answer that is sent | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | "Every cycle is a flower", start page | | |
| 2 | `goal` | "What shall your flower show?" | only `given` | `goal` |
| 3 | `dates` | "When was your last period?" | `given`, `skipped` | rows in `days` |
| | none | "How long is your usual cycle?" Not after two or more periods in step 3 | nothing | `cycle_length` |
| | none | "Is it about the same each time?" | nothing | `is_regular` |
| | none | "Do you take the pill or other hormones?" | nothing | **never** |
| | none | "What often comes before your period?" | nothing | `usual_symptoms` |
| 4 | `birth` | "In which year were you born?" | `given`, `skipped` | **never** |
| 5 | `reminders` | "Shall the app remind you?" | sends `reminder_set` at the end | `period_reminder`, `fertile_reminder`, `daily_reminder` |
| 6 | `flower` | The flower opens up to today | | |

- Somebody who stops in the four pages about the cycle is lost between step 3 and step 4. More than that you should not know.
- From step 4 on, people under 16 send nothing. So look at totals, and do not make a list of the people who stopped there.
- Going back sends a step again. Mixpanel's funnel counts each person once.
- To drop a page, take it out of `FirstStep.swift`. The numbers in `tracked` do not change by themselves, so build your reports with `step_id`.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `PetaldayApp.swift` | |
| `onboarding_started` | Step 1 shows, also after "Delete everything" | `OnboardingView.swift` | |
| `onboarding_step_viewed` | One of the six pages shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | "Continue" on step 2, 3 and 4, "I don't remember", "I don't want to say" | `OnboardingView.swift` | `step`, `question`, `answer` |
| `reminder_set` | The last page is done | `OnboardingView.finish()` | `on` (true when one of the three is on) |
| `onboarding_completed` | The last page is done | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `day_written` | The first thing that is written or marked on a day. **The main action of this app** | `Analytics.wrote()` | |
| `routine_started` | "Start" in a routine | `RoutinePlayer.swift` | `is_free` |
| `routine_finished` | It is done, and at least half of it was played | `RoutinePlayer.swift` | `is_free` |
| `report_opened` | The page for the doctor opens | `HerbariumView.swift` | |

**Never send to Mixpanel:** dates, the goal, symptoms, feelings, notes, weight, which routine or which short read it was, and the year of birth.

**Superwall gets no word about the person.** Only the title, the line, the picture and the id of what was tapped.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/Features/FirstStart/FirstStep.swift`**

```diff
--- a/Sources/Features/FirstStart/FirstStep.swift
+++ b/Sources/Features/FirstStart/FirstStep.swift
@@ -18,4 +18,18 @@ enum FirstStep: Int, CaseIterable {
     }
 
+    /// What Mixpanel gets when this page shows. Only the pages that everybody sees: the others are left out in a pregnancy, so
+    /// a missing one would tell who is pregnant.
+    var tracked: (number: Int, id: String)? {
+        switch self {
+        case .welcome: (1, "welcome")
+        case .goal: (2, "goal")
+        case .dates: (3, "dates")
+        case .birth: (4, "birth")
+        case .reminders: (5, "reminders")
+        case .flower: (6, "flower")
+        case .length, .regular, .hormones, .before: nil
+        }
+    }
+
     /// How tall the plant is on this page: first a seed in the earth.
     var growth: Double {
```

**Change `Sources/Features/FirstStart/OnboardingView.swift`**

```diff
--- a/Sources/Features/FirstStart/OnboardingView.swift
+++ b/Sources/Features/FirstStart/OnboardingView.swift
@@ -60,5 +60,11 @@ struct OnboardingView: View {
         .dynamicTypeSize(...DynamicTypeSize.accessibility3)
         .sensoryFeedback(.impact(weight: .light), trigger: step)
-        .onAppear { stage.sow(rose(0)) }
+        .onAppear {
+            stage.sow(rose(0))
+            Analytics.track("onboarding_started")
+        }
+        .onChange(of: step, initial: true) {
+            if let page = step.tracked { Analytics.track("onboarding_step_viewed", ["step": page.number, "step_id": page.id]) }
+        }
         .onChange(of: days) { stage.show(rose(latest), open: Double(latest)) }
     }
@@ -78,5 +84,5 @@ struct OnboardingView: View {
                     Text("Every cycle is a flower").font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                     Text("One petal for each day. See when your period is likely, write how you are, and keep every cycle.").font(Theme.Typeface.body).foregroundStyle(Theme.ink)
-                    Text("It all stays on this phone. There is no account.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
+                    Text("Your days stay on this phone. There is no account.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                 }
                 .frame(maxWidth: .infinity, alignment: .leading)
@@ -117,5 +123,5 @@ struct OnboardingView: View {
             QuestionPage(title: "In which year were you born?", note: "In the first years other lengths are usual. Under 16 there is nothing about sex in the app.") {
                 NumberWheel(name: "Year of birth", values: Array((diary.today.parts.year - 80...diary.today.parts.year - 8).reversed()), text: { String($0) }, value: $birthYear)
-                QuietButton(title: "I don't want to say") { model.birthYear = nil; move(1) }.frame(maxWidth: .infinity)
+                QuietButton(title: "I don't want to say") { model.birthYear = nil; track(.birth, isGiven: false); move(1) }.frame(maxWidth: .infinity)
             }
         case .reminders:
@@ -191,6 +197,13 @@ struct OnboardingView: View {
     private func store() {
         switch step {
-        case .dates: PeriodKeeper.follow(days, diary, model: model, in: context)
-        case .birth: model.birthYear = birthYear
+        case .goal: track(.goal, isGiven: true)
+        case .dates:
+            PeriodKeeper.follow(days, diary, model: model, in: context)
+            track(.dates, isGiven: !days.isEmpty)
+        case .birth:
+            model.birthYear = birthYear
+            // From here on nothing is sent for people under 16, not even that they answered.
+            Analytics.isOff = model.isChild(diary.today)
+            track(.birth, isGiven: true)
         case .before: if model.answer(AnswerKey.pms) == nil { model.setAnswer("none", for: AnswerKey.pms) }
         default: break
@@ -199,5 +212,13 @@ struct OnboardingView: View {
     }
 
+    /// Only whether there was an answer, never the answer.
+    private func track(_ step: FirstStep, isGiven: Bool) {
+        guard let page = step.tracked else { return }
+        Analytics.track("question_answered", ["step": page.number, "question": page.id, "answer": isGiven ? "given" : "skipped"])
+    }
+
     private func finish() {
+        Analytics.track("reminder_set", ["on": model.periodReminder || model.fertileReminder || model.dailyLogReminder])
+        Analytics.track("onboarding_completed")
         model.seenDay = diary.today
         withAnimation(Motion.slide) { model.onboardingDone = true }
```

**Change `Sources/Data/DayLogs.swift`**

```diff
--- a/Sources/Data/DayLogs.swift
+++ b/Sources/Data/DayLogs.swift
@@ -20,4 +20,5 @@ enum DayLogs {
         if found != nil, log.isEmpty { context.delete(log) }
         try? context.save()
+        Analytics.wrote()
     }
```

**Change `Sources/Data/PeriodKeeper.swift`**

```diff
--- a/Sources/Data/PeriodKeeper.swift
+++ b/Sources/Data/PeriodKeeper.swift
@@ -6,4 +6,5 @@ enum PeriodKeeper {
         DayLogs.markPeriod([day], in: context)
         model.runningStart = day
+        Analytics.wrote()
     }
 
@@ -17,4 +18,5 @@ enum PeriodKeeper {
         DayLogs.markPeriod(current.start...diary.today, in: context)
         model.runningStart = current.start
+        Analytics.wrote()
     }
 
@@ -25,4 +27,5 @@ enum PeriodKeeper {
         DayLogs.markPeriod(current.start...last, in: context)
         if last < diary.today { DayLogs.clearPeriod((last + 1)...diary.today, in: context) }
+        Analytics.wrote()
     }
 
@@ -45,4 +48,5 @@ enum PeriodKeeper {
         let book = CycleBook(model.cycleInput(periodDays: Array(days), today: diary.today))
         model.runningStart = book.isOnPeriod ? book.current?.start : nil
+        if model.onboardingDone { Analytics.wrote() }
     }
 }
```

**Change `Sources/Features/Care/RoutinePlayer.swift`**

```diff
--- a/Sources/Features/Care/RoutinePlayer.swift
+++ b/Sources/Features/Care/RoutinePlayer.swift
@@ -64,5 +64,8 @@ struct RoutinePlayer: View {
         .onChange(of: scenePhase) { if scenePhase != .active { clock.rest() } }
         .onChange(of: clock.isRunning) { UIApplication.shared.isIdleTimerDisabled = clock.isRunning }
-        .onChange(of: clock.stage) { if clock.stage == .done, clock.counts { save() } }
+        .onChange(of: clock.stage) { old, new in
+            if old == .ready { Analytics.track("routine_started", ["is_free": routine.isFree]) }
+            if new == .done, clock.counts { save() }
+        }
         .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
     }
@@ -134,4 +137,5 @@ struct RoutinePlayer: View {
     private func save() {
         DayLogs.change(Day(at: .now), in: context) { if !$0.workouts.contains(routine.id) { $0.workouts.append(routine.id) } }
+        Analytics.track("routine_finished", ["is_free": routine.isFree])
     }
 }
```

**Change `Sources/Features/Herbarium/HerbariumView.swift`**

```diff
--- a/Sources/Features/Herbarium/HerbariumView.swift
+++ b/Sources/Features/Herbarium/HerbariumView.swift
@@ -22,5 +22,8 @@ struct HerbariumView: View {
             RowCard {
                 Button {
-                    if model.entitled { report = Report(text: CycleReport.text(diary)) } else { navigator.askPrice(.report) }
+                    if model.entitled {
+                        report = Report(text: CycleReport.text(diary))
+                        Analytics.track("report_opened")
+                    } else { navigator.askPrice(.report) }
                 } label: {
                     SettingRow(symbol: "stethoscope", title: "A page for your doctor", note: "Dates, averages and symptoms as text", opens: model.entitled ? "square.and.arrow.up" : "lock.fill")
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `day_written`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete everything from `private var page` down in `PlansView.swift`, and the file `OpenBook.swift`, and let the `body` of `PlansView` show `DashboardPaywall` every time. Keep `PaywallConfig.swift`: the store still reads it. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
