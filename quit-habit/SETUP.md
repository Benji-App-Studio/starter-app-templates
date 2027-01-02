# Make Clearstreak yours: accounts, database, events and paywall

Clearstreak runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Clearstreak -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Quarterly | `pro_three_month` | subscription | 3 months | none | $14.99 | `$rc_three_month` |
| Annually (chosen first) | `pro_yearly` | subscription | 1 year | 3 days | $29.99 | `$rc_annual` |
| Lifetime | `pro_lifetime` | non-consumable | for ever | none | $49.99 | `$rc_lifetime` |

Put the two subscriptions in one subscription group. Lifetime is not a subscription: make it under **In-App Purchases**, as a *Non-Consumable*.
The free trial is an introductory offer of the type *Free* on the yearly product. The last column is the plan's name in `PaywallConfig.swift`.

Someone who pays for a plan and then buys Lifetime still has to cancel the plan. The App Store does not do it for them, so answer that question on your support page.

**Check:** all three products say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the paywall is drawn by the files in `Sources/Features/Paywall/`, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X and "Continue with the free version" open the app. Free without paying: the counter, all logging, the check-in, the diary, the Circle,
the breathing exercise `calm`, the first article of each Explore section, and one challenge (`freeChallenges` in `ProgramConfig.swift`).
Locked: the other three breathing exercises, the check-in history, the other articles, a second challenge, and three accessories of the avatar.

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
| `onboarding_complete` | After the plan is made, as the last page but one of the onboarding | `OnboardingPage.swift` |
| `locked_content` | Anything locked, and "Get Clearstreak Premium" in Settings | `RouterPaywall.swift`, opened with `router.open(.paywall)` |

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
@@ -20,5 +20,8 @@ ACCENT_DARK = 8EA8FF
 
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
   Clearstreak:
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
/// The paywall itself is `DashboardPaywall`. Superwall buys from inside it, so there are no plans to load here.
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

/// The paywall from the Superwall dashboard. It closes from its X and from "Continue with the free version", after a
/// purchase or a restore, and when the dashboard decides to show no paywall. Without a connection it says so and
/// offers another try.
struct DashboardPaywall: View {
    @State private var attempt = 0
    let placement: String
    let onPurchased: () -> Void
    let onRestored: () -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            ProgressView()
            SuperwallKit.PaywallView(
                placement: placement,
                onRequestDismiss: { _, result in
                    switch result {
                    case .purchased: onPurchased()
                    case .restored: onRestored()
                    case .declined: onClose()
                    }
                },
                onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                onErrorView: { _ in PaywallFailed(onRetry: { attempt += 1 }, onClose: onClose) }
            )
            .id(attempt)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // A web page cannot be carried off part by part, so all of it comes up and goes down with the page turn.
        .gustDock()
        .ignoresSafeArea()
    }
}

/// Comes up in place when the paywall could not load. Nobody is held here: the free version is one tap away.
private struct PaywallFailed: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    let onRetry: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            FieldMessage(text: "The plans couldn't load. Check your connection.", isProblem: true)
            PrimaryButton(title: "Try again", action: onRetry)
            QuietButton(title: PaywallConfig.freeVersion, action: onClose)
        }
        .card()
        .padding(.horizontal, Theme.Spacing.gutter)
        .offset(y: isShown || reduceMotion ? 0 : Theme.Spacing.section * 2)
        .opacity(isShown ? 1 : 0)
        .animation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion), value: isShown)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { isShown = true }
    }
}
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -3,9 +3,11 @@ import SwiftUI
 /// The soft paywall: Premium benefits, three plans (annual with a trial selected), the purchase
 /// button, Restore, Terms and Privacy, Close and "Continue with the free version". Shows the paywall
-/// from the RevenueCat dashboard instead when `PaywallConfig.style` says so.
+/// from the Superwall dashboard instead when its key is set.
 struct PaywallView: View {
     @Environment(AppModel.self) private var model
     @Environment(PurchaseStore.self) private var store
     @Environment(\.openURL) private var openURL
+    /// Where it was opened, for the Superwall dashboard.
+    let placement: String
     /// Premium was opened by a new purchase.
     let onPurchased: () -> Void
@@ -23,15 +25,15 @@ struct PaywallView: View {
         Group {
             if store.showsDashboardPaywall {
-                DashboardPaywall(onPurchased: onPurchased)
+                DashboardPaywall(placement: placement, onPurchased: { opened = .purchase }, onRestored: { opened = .restore }, onClose: onClose)
             } else {
                 page
             }
         }
-        .overlay(alignment: .topTrailing) {
-            IconButton(title: "Close", systemImage: "xmark", action: onClose)
-                .background(Theme.onSky, in: .circle)
-                .padding(.trailing, Theme.Spacing.gutter)
-                .gustStill()
+        .alert(PaywallConfig.purchasedTitle, isPresented: $opened.isPresent, presenting: opened) { opening in
+            Button("OK") { opening == .purchase ? onPurchased() : onClose() }
+        } message: { opening in
+            Text(opening == .purchase ? PaywallConfig.purchasedMessage : PaywallConfig.restoredMessage)
         }
+        .sensoryFeedback(.success, trigger: opened) { _, new in new != nil }
     }
 
@@ -52,12 +54,12 @@ struct PaywallView: View {
                 .gustStill()
         }
-        .noticeAlert($notice)
-        .alert(PaywallConfig.purchasedTitle, isPresented: $opened.isPresent, presenting: opened) { opening in
-            Button("OK") { opening == .purchase ? onPurchased() : onClose() }
-        } message: { opening in
-            Text(opening == .purchase ? PaywallConfig.purchasedMessage : PaywallConfig.restoredMessage)
+        .overlay(alignment: .topTrailing) {
+            IconButton(title: "Close", systemImage: "xmark", action: onClose)
+                .background(Theme.onSky, in: .circle)
+                .padding(.trailing, Theme.Spacing.gutter)
+                .gustStill()
         }
+        .noticeAlert($notice)
         .sensoryFeedback(.selection, trigger: selected)
-        .sensoryFeedback(.success, trigger: opened) { _, new in new != nil }
     }
```

**Change `Sources/Features/Flows/RouterPaywall.swift`**

```diff
--- a/Sources/Features/Flows/RouterPaywall.swift
+++ b/Sources/Features/Flows/RouterPaywall.swift
@@ -9,5 +9,5 @@ struct RouterPaywall: View {
 
     var body: some View {
-        PaywallView(onPurchased: purchased, onClose: router.close)
+        PaywallView(placement: "locked_content", onPurchased: purchased, onClose: router.close)
     }
```

**Change `Sources/Features/Onboarding/OnboardingPage.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingPage.swift
+++ b/Sources/Features/Onboarding/OnboardingPage.swift
@@ -72,5 +72,5 @@ struct OnboardingPage: View {
             LoaderStep(onDone: advance)
         case .paywall:
-            PaywallView(onPurchased: advance, onClose: finish)
+            PaywallView(placement: "onboarding_complete", onPurchased: advance, onClose: finish)
         case .winningTrial:
             OnboardingTrophyStep(trophy: .winningTrial, onClose: finish)
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -19,5 +19,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -29,19 +29,14 @@ protocol PurchaseService: AnyObject {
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
@@ -27,15 +27,7 @@ struct Benefit: Identifiable {
 }
 
-enum PaywallStyle {
-    /// The paywall designed in the RevenueCat dashboard (needs a key).
-    case revenueCat
-    /// The paywall in `Features/Paywall` (works with or without a key).
-    case custom
-}
-
 /// The soft paywall: shown at the end of onboarding and whenever a Premium item is tapped.
 /// The benefits list is exactly what Premium unlocks in the app.
 enum PaywallConfig {
-    static let style: PaywallStyle = .custom
     static let headline = "Unlock \(AppConfig.name)"
     static let subheadline = "Everything you need for every craving, every day."
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

- After a purchase the app still says "Congratulations!" and gives the trophy "The winning trial". Restore still says that every feature is unlocked.
- After the onboarding the old page stands on the drawn sky. The new one has the light of the sky, as in the pictures, in both places.
- The old page flies in part by part, as the other pages do. A web page cannot do that, so the new one comes up from below as one page.
- **Nothing about the person goes to Superwall.** This paywall shows no name, so the app sends no user attribute. Keep it so: a quit date, a number of cigarettes or the money saved would tell
  Superwall about an addiction, also when you only want to choose a paywall by it.

**Check:** the app builds, and after the onboarding your Superwall paywall shows, with your three prices.

## 3. Supabase: your database

Clearstreak keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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

| File | What it says now | True with Supabase |
|---|---|---|
| `KeepProgressStep.swift` | "Everything you log stays on this iPhone, \(name). No account, no password, nothing to remember." | "Everything you log is saved on this iPhone, \(name), with a private copy online. No password, nothing to remember." |
| `CircleRulesCard.swift` | "Be kind to yourself. Write what's true for you today. Every post stays on this iPhone." | "Be kind to yourself. Write what's true for you today. Nobody else in the app sees your posts." |
| `SettingsDataGroup.swift` | "… and post is removed. This cannot be undone. Your profile and settings stay." | "… and post is removed, here and online. This cannot be undone. Your profile and settings stay on this iPhone." |

The new sentences are true only when you have done what they say. The paywall makes no promise about where the data is, so its text can stay.

### Private by nature

**An addiction, a craving, a slip, a mood and a diary are about a person's health.** Many laws protect this kind of data more than other data. Before you send it:

- Ask first. Show one clear page, "Keep a private copy of my journey?", with Yes and No. With No, send nothing to Supabase. The app works the same.
- In App Store Connect › App Privacy, add *Health* and *Sensitive Info* to what you collect, linked to the user. Never use it for ads.
- Look at the tables in the dashboard as little as you can. The rules keep other users out, but the owner of the project can read every row.

You can also send less. `craving_logs`, `slips`, `check_ins`, `memories` and `circle_posts` say the most about a person, and the app works without them in Supabase.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The onboarding answers and the settings. **Sensitive** | `user_id` | `AppModel`: `UserProfile`, `AvatarStyle`, `ReminderSettings` | `OnboardingView.finish()`, and when the profile or a setting changes (see below) | with the user |
| `check_ins` | One daily check-in. **Sensitive** | `id` | `CheckIn` | `CheckInFlow.save()` | `DiaryEntry+Delete.swift` |
| `craving_logs` | One craving and what helped. **Sensitive** | `id` | `CravingLog` | `CravingFlow.save()` | `DiaryEntry+Delete.swift` |
| `slips` | "I smoked". **Sensitive** | `id` | `Slip` | `SmokedFlow.save()` | `DiaryEntry+Delete.swift`, and Undo in `UndoBar.revert()` |
| `breath_sessions` | A finished breathing exercise | `id` | `BreathSession` | `BreatheFlow.finish()` | `DiaryEntry+Delete.swift` |
| `substitutes` | Gum, lozenges, patches or an e-cigarette. **Sensitive** | `user_id,kind` | `Substitute` | `SubstitutesFlow.save()` | `SubstitutesFlow.remove()` |
| `memories` | A note in the diary. **Sensitive** | `id` | `Memory` | `MemoryFlow.save()` | `DiaryEntry+Delete.swift` |
| `circle_posts` | A post in the Circle. **Sensitive** | `id` | `CirclePost` | `LocalCommunityService.publish()` and `LocalCommunityService.toggleLike()` | `LocalCommunityService.delete()` and `DiaryEntry+Delete.swift` |
| `challenges` | A goal to save for or a day to reach | `id` | `Challenge` | `ChallengeFlow.save()` | `ChallengesSection.delete()` and `DiaryEntry+Delete.swift` |
| `trophy_unlocks` | A trophy that was won | `user_id,trophy_id` | `TrophyUnlock` | `TrophyAwarder.award()` | with the user |
| `article_reads` | An article marked as read | `user_id,article_id` | `ArticleRead` | `ArticleView.markRead()` | with the user |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **No model has an id yet.** The seven tables with the key `id` need `remoteID` on their model, as the rules below say. The change for `CheckIn` shows how. The other three find their row by what it is about.
- **The profile changes in many places:** `ProfileView.swift`, `SettingsHabitsGroup.swift`, `SettingsRemindersGroup.swift`, `AvatarEditor.swift`, `QuitDateSheet.swift`, `SmokedFlow.swift`, `UndoBar.swift`, and
  `GoalWatcher.swift` for the goals that were celebrated. Send the whole `ProfileRow` again after each.
- A challenge can change from a budget to a date. Then send `null` for `budget`, or the old amount stays.
- The app saves no photos, so there is no bucket for files.
- Money saved, smoke-free days, points and the level are worked out from these rows. Do not store them.
- `AppModel.entitled` is about paying: Superwall knows it.

### The Circle is not a community

The Circle looks like a place to meet others, but every post is the person's own. `LocalCommunityService` keeps it on the phone, and the heart is the writer's own. So `circle_posts` has the same rule as the other tables: one person, own rows.

Do you want people to read each other's posts? That is a new feature, not a setting. Do not open `circle_posts` for it: people wrote there for themselves. It needs its own tables (posts that everybody may read and only the writer may change,
and likes with one row for each person and post), a made-up name for each writer, and no link to the quit data. Apple also asks for a way to report a post, to block a person, a filter for bad content, and somebody who answers within a day.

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,trophy_id".
    static func save(_ row: some Encodable & Sendable, in table: String, key: String) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).upsert(row, onConflict: key).execute()
    }

    static func delete(from table: String, matching values: [String: String]) async throws {
        guard let client, try await userID() != nil else { return }
        try await client.from(table).delete().match(values).execute()
    }

    /// "Delete my data": the user, and with it every row.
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
    let name: String
    let identity: String?
    let birth_year: Int?
    let reason: String?
    let fears: [String]
    let timing: String?
    let quit_date: Date?
    let started_age, tries, last_challenge: String?
    let per_day, per_pack: Int
    let pack_cost: Double
    let currency_code, affirmation: String
    let joined_at: Date
    let appearance, avatar_character, avatar_background, avatar_accessory: String
    let reminder_on: Bool
    let reminder_hour, reminder_minute: Int
    let reminder_prompt_shown, avatar_tip: Bool
    let seen_goals: [String]
}

extension ProfileRow {
    /// Save it when the onboarding ends, and again when the profile or a setting changes.
    @MainActor
    init(model: AppModel) {
        let (profile, avatar, reminder) = (model.profile, model.avatar, model.reminder)
        self.init(
            name: profile.name, identity: profile.identity?.rawValue, birth_year: profile.birthYear,
            reason: profile.reason?.rawValue, fears: profile.fears.map(\.rawValue), timing: profile.timing?.rawValue,
            quit_date: profile.quitDate, started_age: profile.startedAge?.rawValue, tries: profile.tries?.rawValue,
            last_challenge: profile.lastChallenge?.rawValue, per_day: profile.perDay, per_pack: profile.perPack,
            pack_cost: profile.packCost, currency_code: profile.currencyCode, affirmation: profile.affirmation,
            joined_at: profile.joinedAt, appearance: model.appearance.rawValue, avatar_character: avatar.character.rawValue,
            avatar_background: avatar.background.rawValue, avatar_accessory: avatar.accessory.rawValue,
            reminder_on: reminder.enabled, reminder_hour: reminder.hour, reminder_minute: reminder.minute,
            reminder_prompt_shown: model.reminderPromptShown, avatar_tip: model.showsAvatarTip,
            seen_goals: model.seenGoals.sorted()
        )
    }
}

nonisolated struct CheckInRow: Encodable, Sendable {
    let id: UUID
    let date: Date
    let emotion: String?
    let details: [String]
    let because: String
    let confidence: Int?
}

extension CheckIn {
    /// Sends the check-in to Supabase. Call it after it is saved on the phone.
    func send() {
        let row = CheckInRow(id: remoteID, date: date, emotion: emotion, details: details, because: because, confidence: confidence)
        Task { try? await Backend.save(row, in: "check_ins", key: "id") }
    }

    /// Removes it from Supabase. Call it before the check-in is deleted on the phone.
    func remove() {
        let id = remoteID.uuidString.lowercased()
        Task { try? await Backend.delete(from: "check_ins", matching: ["id": id]) }
    }
}
```

These two rows are ready. Write the others in the same way, from the table above.

**Change `Sources/Data/CheckIn.swift`**

```diff
--- a/Sources/Data/CheckIn.swift
+++ b/Sources/Data/CheckIn.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class CheckIn {
+    /// The id of this check-in in Supabase. It never changes.
+    var remoteID = UUID()
     var date: Date
     /// `CheckInEmotion` raw value; nil means "I'm feeling indifferent today".
```

**Change `Sources/Features/Flows/CheckIn/CheckInFlow.swift`**

```diff
--- a/Sources/Features/Flows/CheckIn/CheckInFlow.swift
+++ b/Sources/Features/Flows/CheckIn/CheckInFlow.swift
@@ -66,8 +66,12 @@ struct CheckInFlow: View {
 
     private func save() {
-        context.insert(CheckIn(emotion: emotion?.rawValue, details: details,
-                               because: because.trimmingCharacters(in: .whitespacesAndNewlines),
-                               confidence: prefersNot ? nil : confidence?.rawValue))
+        let checkIn = CheckIn(emotion: emotion?.rawValue, details: details,
+                              because: because.trimmingCharacters(in: .whitespacesAndNewlines),
+                              confidence: prefersNot ? nil : confidence?.rawValue)
+        context.insert(checkIn)
         try? context.save()
+        checkIn.send()
+        // No emotion and no confidence here: how a person feels is not for statistics.
+        Analytics.track("check_in_saved")
         TrophyAwarder.award(.firstCheckIn, in: context, celebrations: celebrations)
         saved += 1
```

**Change `Sources/Features/Diary/DiaryEntry+Delete.swift`**

```diff
--- a/Sources/Features/Diary/DiaryEntry+Delete.swift
+++ b/Sources/Features/Diary/DiaryEntry+Delete.swift
@@ -12,5 +12,7 @@ extension DiaryEntry {
     func delete(in context: ModelContext) {
         switch source {
-        case .checkIn(let row): context.delete(row)
+        case .checkIn(let row):
+            row.remove()
+            context.delete(row)
         case .craving(let row): context.delete(row)
         case .slip(let row): context.delete(row)
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -41,4 +54,6 @@ struct OnboardingView: View {
             model.showsAvatarTip = true
             model.onboardingDone = true
+            let row = ProfileRow(model: model)
+            Task { try? await Backend.save(row, in: "profiles", key: "user_id") }
         }
     }
```

The profile is sent at the end of the onboarding. `CheckInFlow` also sends the event `check_in_saved`; step 4 lists them all.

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

In this app that button is "Delete my data" in Settings (`SettingsDataGroup.clearData()`). Call `Backend.deleteAccount()` there, **before** the phone is emptied. If it fails, say so and offer another try: nobody may think that a diary is gone when it is not.
On the phone this button keeps the profile and the settings. In Supabase everything goes, the profile too. Do not send the profile again by yourself: the next thing that the person saves makes a new user.

**Check:** finish the onboarding and one daily check-in. `profiles` and `check_ins` each have one row. Delete the check-in in the Diary: its row is gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

The onboarding is a talk with two guides, Nimbus and Pip. There are 28 steps in `OnboardingStep`; `OnboardingFlow.next()` decides which ones a person sees. A step sends `onboarding_step_viewed`, and a question also sends `question_answered`.
**The answers are not sent.** They tell about an addiction, so the event only says `given`. The theme is the one exception.

| Step | `step_id` | What it asks | Answer that is sent | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | Start page, "Congratulations!" | | |
| 2 | `chatIntro` | Nimbus says hello | | |
| 3 | `chatProgram` | Nimbus tells about the plan | | |
| 4 | `chatSteps` | Nimbus tells about small steps | | |
| 5 | `chatDuo` | Nimbus and Pip: "Ready to start your journey?" | | |
| 6 | `name` | "What should we call you?" | `given` | `name` |
| 7 | `identity` | "You identify yourself as:" | `given` | `identity`: `woman`, `man`, `nonBinary`, `other` |
| 8 | `birthYear` | "What is your year of birth?" | `given` | `birth_year` |
| 9 | `reason` | "Which of the following is the main reason you want to change?" | `given` | `reason`: `health`, `family`, `wellBeing`, `money`, `child`, `freedom` |
| 10 | `fears` | "What are your main fears and concerns?" | `given` | `fears`: `weightGain`, `cravings`, `stress`, `lowMood`, `focus`, `withdrawal`, `social`, `failure` |
| 11 | `reassurance` | A card for each fear, no question | | |
| 12 | `timing` | "When do you want to quit smoking?" | `given` | `timing`: `now`, `soon`, `alreadyQuit`, `unsure` |
| 13 | `quitDate` | "What is your quit date?" Not after `unsure` | nothing is sent | `quit_date` |
| 14 | `stayQuit` | "Stay a non-smoker", no question. Only when the date has passed | nothing is sent | |
| 15 | `startedAge` | "When did you start smoking?" | `given` | `started_age`: `under18`, `from18`, `from25`, `from35`, `from50`, `over65` |
| 16 | `tries` | "How many times have you tried to quit?" | `given` | `tries`: `never`, `fewTimes`, `manyTimes` |
| 17 | `lastChallenge` | "What was the challenge to overcome last time?" Only after an earlier try | nothing is sent | `last_challenge`: `confidence`, `negativeEvents`, `positiveEvents`, `support`, `socialPressure` |
| 18 | `circle` | "A space that's yours", no question | | |
| 19 | `perDay` | "How many cigarettes did you smoke per day?" | `given` | `per_day` |
| 20 | `perPack` | "How many cigarettes did a pack contain?" | `given` | `per_pack` |
| 21 | `packCost` | "How much did a pack of cigarettes cost?" | `given` | `pack_cost`, `currency_code` |
| 22 | `theme` | "Choose your theme" | `light`, `dark`, `system` | `appearance` |
| 23 | `keepProgress` | "Your journey has just begun!", no question | | |
| 24 | `yearValue` | What one year gives back, no question | | |
| 25 | `freshStart` | The trophy "A fresh start" | | a row in `trophy_unlocks` |
| 26 | `loader` | Makes the plan | | |
| 27 | `paywall` | The paywall. It has its own events | | |
| 28 | `winningTrial` | The trophy "The winning trial", only after a purchase. Nothing is sent | | a row in `trophy_unlocks` |

Steps 13, 14 and 17 send nothing at all. They show only after a certain answer, so "this person saw *Stay a non-smoker*" would already tell the answer. The numbers 13, 14 and 17 are missing in your report for that reason.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `ClearstreakApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingView.swift` | `step`, `question`, `answer` (`given`, or the theme) |
| `onboarding_completed` | The plan is made and the paywall comes | `OnboardingView.swift` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts, or Lifetime is bought | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `reminder_set` | The iOS question about notifications is answered | `ReminderPrompt.enable()`, and `SettingsRemindersGroup.swift` | `on`, `hour` |
| `check_in_saved` | The daily check-in is saved. **The main action of this app** | `CheckInFlow.save()` | none, on purpose |
| `entry_saved` | A craving, a cigarette or a memory is saved | `CravingFlow.save()`, `SmokedFlow.save()`, `MemoryFlow.save()` | none, on purpose |
| `breathing_finished` | A breathing exercise ends | `BreatheFlow.finish()` | `is_free` |
| `challenge_added` | A new challenge is saved | `ChallengeFlow.save()` | none, on purpose |
| `article_read` | "Mark as read" | `ArticleView.markRead()` | `is_free` |

`entry_saved` is one event for three things, and it does not say which. An event called "craving" or "smoked" would write down a person's setbacks, with the time, in a statistics tool.

**Never send to Mixpanel:** the name, the gender, the year of birth, the reason, the fears, the quit date, anything about cigarettes or money, a craving, a slip, a mood, a note, a memory, a post, a challenge's name, a substitute, or the title of an article.
Every question except `theme` sends only `given`. The steps `quitDate`, `stayQuit` and `lastChallenge` are never sent.

**Superwall gets nothing about the person.** The paywall shows no name, so there is no user attribute.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/ClearstreakApp.swift`**

```diff
--- a/Sources/ClearstreakApp.swift
+++ b/Sources/ClearstreakApp.swift
@@ -22,4 +22,8 @@ struct ClearstreakApp: App {
                 .environment(celebrations)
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
@@ -8,4 +8,17 @@ enum OnboardingStep: Hashable, CaseIterable {
     case perDay, perPack, packCost, theme, keepProgress, yearValue, freshStart, loader, paywall, winningTrial
 
+    /// For the events: the name of the case, and its place in the list from 1.
+    var id: String { String(describing: self) }
+    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }
+
+    /// False for pages that show only after a certain answer: that someone saw "Stay a non-smoker" already tells what
+    /// they answered. The paywall has events of its own, and the trophy comes after a purchase.
+    var isTracked: Bool {
+        switch self {
+        case .quitDate, .stayQuit, .lastChallenge, .paywall, .winningTrial: false
+        default: true
+        }
+    }
+
     /// Quiz pages share the mascot-and-bubble layout and show the progress bar.
     var isQuiz: Bool {
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -31,4 +31,17 @@ struct OnboardingView: View {
         }
         .sensoryFeedback(.selection, trigger: flow.path.count)
+        .onChange(of: flow.step, initial: true, track)
+    }
+
+    /// The answers tell about a habit and a person, so an event only says that a question was answered. The theme is the
+    /// one answer that is sent.
+    private func track(from old: OnboardingStep, to new: OnboardingStep) {
+        if old == new { Analytics.track("onboarding_started") }
+        if old != new, flow.movedForward, old.isTracked, old.isQuiz || old == .theme {
+            Analytics.track("question_answered", ["step": old.number, "question": old.id,
+                                                  "answer": old == .theme ? model.appearance.rawValue : "given"])
+        }
+        if new == .paywall { Analytics.track("onboarding_completed") }
+        if new.isTracked { Analytics.track("onboarding_step_viewed", ["step": new.number, "step_id": new.id]) }
     }
 
```

**Change `Sources/Features/Flows/CheckIn/ReminderPrompt.swift`**

```diff
--- a/Sources/Features/Flows/CheckIn/ReminderPrompt.swift
+++ b/Sources/Features/Flows/CheckIn/ReminderPrompt.swift
@@ -56,4 +56,5 @@ struct ReminderPrompt: View {
             let isAllowed = await ReminderScheduler.requestPermission()
             isWorking = false
+            Analytics.track("reminder_set", ["on": isAllowed, "hour": model.reminder.hour])
             guard isAllowed else {
                 isDenied = true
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `check_in_saved`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView` show `DashboardPaywall` every time and take out its `page`. Then delete `PaywallHeader.swift`, `PaywallPlans.swift`, `PlanRow.swift`, `PaywallFooter.swift` and `PaywallLinks.swift`. In `PaywallConfig` keep `plans` (the practice service needs them), `freeVersion`, and the words of the "Congratulations!" message. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
