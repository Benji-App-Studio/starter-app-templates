# Make BiteCount yours: accounts, database, events and paywall

BiteCount runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme BiteCount -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly (chosen first) | `pro_yearly` | subscription | 1 year | none | $83.99 | `$rc_annual` |
| Monthly | `pro_monthly` | subscription | 1 month | none | $14.99 | `$rc_monthly` |
| Family, yearly | `pro_family_yearly` | subscription | 1 year | none | $119.99 | `family_annual` |
| Yearly, welcome price | `pro_welcome_yearly` | subscription | 1 year | none | $20.99 | `offer_annual` |

Put all four in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

- **Family Sharing:** turn it on for `pro_family_yearly` and for no other. Apple does not let you turn it off again.
- **The welcome price** is a product of its own, because the page promises that the price stays. Everybody who has seen it finds it in the plan list later. Do not add a countdown to it.

**Check:** all four say *Ready to Submit*.

## 2. Superwall: the real paywall

Today `PaywallPage.swift` and `OfferPage.swift` draw the two pages with a price, with the words and prices of `PaywallConfig.swift`. At the end of this step they come from your Superwall account and look the same.
It is a **soft** paywall: "Not now" goes on to the free app. After the first "Not now" a person sees the welcome price, once.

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

The prompt makes **two** paywalls: "BiteCount plans" and "BiteCount welcome". Publish both.

5. Make three campaigns, one for each placement below. Each gets its paywall, for everyone without the `pro` entitlement, at 100%.

| Placement | Campaign and paywall | When it shows | In the code |
|---|---|---|---|
| `onboarding_complete` | "After the quiz": BiteCount plans | After the quiz, as a full page | `KitchenView.swift` |
| `welcome_offer` | "Welcome price": BiteCount welcome | After "Not now" on the page before, once | `KitchenView.swift` |
| `locked_content` | "Locked": BiteCount plans | Every lock in the app and "See Premium" in Settings, as a sheet | `PaywallSheet.swift` |

To sell without the welcome price, leave its campaign and the second paywall out, and let `KitchenView.leavePrice()` do only `model.funnel = .mealtimes`. The campaign alone is not enough: the app would still put the welcome price in the plan list.

What is free and what is Premium does not change:

- **Free:** the donut, all foods and own foods, meals, water, activity, weight, the 12 and 14 and 16 hour fasts, the first lessons and recipes, and the reminders.
- **Premium:** the other lessons and recipes, "Your week", fibre, sugars, fat and salt, and the longer fasts.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = F47A6E
 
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
   BiteCount:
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

    let supportsDashboardPaywall = true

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

/// A paywall from the Superwall dashboard. It closes from its own buttons, after a purchase, and when the dashboard
/// decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    enum Placement: String {
        case onboarding = "onboarding_complete"
        case welcome = "welcome_offer"
        case locked = "locked_content"
    }

    let placement: Placement
    /// The title, for a locked thing: "This recipe is Premium".
    var title = PaywallConfig.title
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        ZStack {
            Theme.page.ignoresSafeArea()
            ProgressView()
            if isReady {
                PaywallView(
                    placement: placement.rawValue,
                    params: ["title": title, "close_title": placement == .locked ? "Close" : "Not now"],
                    onRequestDismiss: { _, result in close(after: result) },
                    onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            // Someone who has seen the welcome price finds it in the plan list. Nothing else about the person is sent.
            Superwall.shared.setUserAttributes(["has_welcome_price": model.hasWelcomePrice])
            isReady = true
        }
    }

    /// Premium is open before the page closes, so nobody who has just paid sees the welcome price.
    private func close(after result: PaywallResult) {
        switch result {
        case .purchased, .restored: model.entitled = true
        default: break
        }
        onClose()
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("The prices did not load. Check your connection.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
            Button("Try again") { attempt += 1 }.buttonStyle(.strongChip)
            Button("Not now", action: onClose).buttonStyle(.chip)
        }
        .padding(Theme.Spacing.gutter)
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
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -9,4 +9,6 @@ protocol PurchaseService: AnyObject {
     func plans() async throws -> [Plan]
     func purchase(_ planID: PlanID) async throws -> PurchaseOutcome
+    /// True when the paywall comes from the Superwall dashboard, false for the practice paywall of the app.
+    var supportsDashboardPaywall: Bool { get }
     /// The entitlement after restoring.
     func restore() async throws -> Bool
@@ -18,19 +20,14 @@ enum PurchaseOutcome {
     /// Someone else has to approve it first (Ask to Buy).
     case pending
-    /// Paid, but the entitlement did not open: the product is not attached to it in RevenueCat.
+    /// Paid, but the entitlement did not open: the product is not attached to it in the store account.
     case notActive
 }
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
+    /// Superwall when a key is set in `Config/Secrets.xcconfig`, practice purchases otherwise.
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
@@ -19,4 +19,6 @@ final class PurchaseStore {
     private weak var model: AppModel?
 
+    var supportsDashboardPaywall: Bool { service.supportsDashboardPaywall }
+
     func plan(_ id: PlanID) -> Plan? {
         plans.first { $0.id == id }
```

**Change `Sources/Purchases/MockPurchaseService.swift`**

```diff
--- a/Sources/Purchases/MockPurchaseService.swift
+++ b/Sources/Purchases/MockPurchaseService.swift
@@ -8,4 +8,6 @@ final class MockPurchaseService: PurchaseService {
     private var onChange: (Bool) -> Void = { _ in }
 
+    let supportsDashboardPaywall = false
+
     func configure(onChange: @escaping (Bool) -> Void) {
         self.onChange = onChange
```

**Change `Sources/Features/Paywall/PaywallSheet.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallSheet.swift
+++ b/Sources/Features/Paywall/PaywallSheet.swift
@@ -11,8 +11,21 @@ private struct PaywallSheet: View {
     let lock: PremiumLock
     @Environment(AppModel.self) private var model
+    @Environment(PurchaseStore.self) private var store
     @Environment(\.dismiss) private var dismiss
     @Environment(\.dynamicTypeSize) private var textSize
 
     var body: some View {
+        Group {
+            if store.supportsDashboardPaywall {
+                DashboardPaywall(placement: .locked, title: lock.title) { dismiss() }
+            } else {
+                practice
+            }
+        }
+        .onAppear { Analytics.track("premium_asked", ["lock": lock.id]) }
+        .onChange(of: model.entitled) { _, entitled in if entitled { dismiss() } }
+    }
+
+    private var practice: some View {
         VStack(spacing: 0) {
             KitchenHeader(scene: KitchenScene(height: textSize.isAccessibilitySize ? 110 : 148, look: DonutLook(mix: model.sprinkles), mood: .point, berryAt: 0.84))
@@ -23,5 +36,4 @@ private struct PaywallSheet: View {
         .background { Theme.page.ignoresSafeArea() }
         .presentationDragIndicator(.visible)
-        .onChange(of: model.entitled) { _, entitled in if entitled { dismiss() } }
     }
 }
```

**Change `Sources/Features/Kitchen/KitchenView.swift`**

```diff
--- a/Sources/Features/Kitchen/KitchenView.swift
+++ b/Sources/Features/Kitchen/KitchenView.swift
@@ -53,5 +53,32 @@ struct KitchenView: View {
         }
         .background { Theme.page.ignoresSafeArea() }
+        .accessibilityHidden(showsDashboard)
+        .overlay {
+            if showsDashboard {
+                DashboardPaywall(placement: model.funnel == .offer ? .welcome : .onboarding, onClose: closeDashboard)
+                .id(model.funnel)
+                .transition(Motion.laid(reduceMotion: reduceMotion))
+            }
+        }
+        .animation(Motion.reduced(Motion.table, reduceMotion), value: model.funnel)
         .sensoryFeedback(.impact(weight: .light), trigger: model.quizStep)
+        .onChange(of: model.quizStep, initial: true) { _, id in
+            guard model.funnel == .quiz, !model.isChangingAnswers, id != "target" else { return }
+            if id == QuizSteps.all[0].id { Analytics.track("onboarding_started") }
+            Analytics.track("onboarding_step_viewed", ["step": (QuizNavigator.index(of: id) ?? 0) + 1, "step_id": id])
+        }
+    }
+
+    /// The two pages with a price come from Superwall once there is a key.
+    private var showsDashboard: Bool {
+        store.supportsDashboardPaywall && (model.funnel == .paywall || model.funnel == .offer)
+    }
+
+    private func closeDashboard() {
+        switch model.funnel {
+        case .paywall: leavePrice()
+        case .offer: model.funnel = .mealtimes
+        default: break // A purchase has moved on already.
+        }
     }
 
@@ -76,6 +103,19 @@ struct KitchenView: View {
     private var isFirstChange: Bool { model.isChangingAnswers && step.id == AppModel.firstChange }
 
+    /// What Mixpanel hears about a question, nil for nothing. Body, health and food only say that there was an answer.
+    private var answerForAnalytics: String? {
+        switch step.id {
+        case "welcome", "target", "plan": nil
+        case "hardMeal", "extras", "learning":
+            model.answers.selections(step.id).sorted().joined(separator: ",")
+        default: "given"
+        }
+    }
+
     private func next() {
         isTyping = false
+        if !model.isChangingAnswers, let answerForAnalytics {
+            Analytics.track("question_answered", ["step": (QuizNavigator.index(of: step.id) ?? 0) + 1, "question": step.id, "answer": answerForAnalytics])
+        }
         guard let id = QuizNavigator.next(after: step.id, answers: model.answers) else { return finish() }
         isForward = true
@@ -98,4 +138,5 @@ struct KitchenView: View {
             try? context.save()
         }
+        Analytics.track(model.isChangingAnswers ? "answers_changed" : "onboarding_completed")
         model.finishQuiz()
     }
@@ -103,5 +144,5 @@ struct KitchenView: View {
     /// "Not now": the welcome price once, if the store has that product.
     private func leavePrice() {
-        let isNew = !model.hasWelcomePrice && store.plan(.offer) != nil
+        let isNew = !model.hasWelcomePrice && (store.supportsDashboardPaywall || store.plan(.offer) != nil)
         if isNew { model.hasWelcomePrice = true }
         model.funnel = isNew ? .offer : .mealtimes
```

The lines with `Analytics` are events of step 4. They come now, because these two files change only once.

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. Finish the quiz: "BiteCount plans" opens. "Not now" opens "BiteCount welcome", and "No, thank you" opens the mealtimes. In the app, tap a locked recipe: the title says "This recipe is Premium", and the first plan now has the welcome price.
Then buy the yearly plan after a new quiz: the mealtimes come at once, **without** the welcome price.

## 3. Supabase: your database

BiteCount keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Read this first: these rows are about a person's health

What somebody eats, their weight, their age and their fasts are health data. In many countries this has stricter rules.

- Name all of it in your privacy policy and in App Store Connect › App Privacy, under *Health & Fitness* and *Contact Info* (the name), before you send the first row.
- Ask the person before you send it, and say why: the data is there again on a new phone.
- The safest start is `profiles` alone. To leave a table out, take `Mirrored` off its model in `Rows.swift`.
- **The answer to the health question stays on the phone.** The quiz asks about pregnancy, an eating disorder, diabetes and high blood pressure, and says "The answer stays on this iPhone". The app keeps that promise.
  It also does not send what would give the answer away: the target weight, the pace, and the calories that it suggests. `daily_calories` is only filled when a person sets a goal by hand. Keep it like this.

### Promises to change first

The app tells people that their data stays on the phone. From the first row you send, that is not true any more. Change these words **in the same version** that connects Supabase,
together with your privacy policy and App Store Connect › App Privacy. Or leave that data out of Supabase, and keep the promise.

| File | What it says now |
|---|---|
| `SettingsView.swift` | "Everything you log stays on this iPhone." |
| `SettingsView.swift` | "Your foods, weights, answers, mealtimes and settings are removed from this iPhone." Say that the copy in your database goes too. |
| `QuizSteps.swift` | "Your plan gets more careful. The answer stays on this iPhone." **Stays true**, if you keep the health question out as above. |

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | When it is sent | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers and settings of one person | `user_id` | `AppModel` | When the quiz ends, when one of them changes, and at each start | with the user |
| `food_logs` | One food in the log | `id` | `FoodLog` | With each save | When the food is taken out |
| `saved_foods` | A food that the person made | `id` | `SavedFood` | With each save | When the food is taken out |
| `water_logs` | The glasses of one day | `user_id`, `day` | `WaterLog` | With each save | with the user |
| `activity_logs` | A walk, a run, a class | `id` | `ActivityLog` | With each save | When the activity is taken out |
| `weight_entries` | One weight | `id` | `WeightEntry` | With each save | When the weight is taken out |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**What to know before you write code**

- **You do not have to change the screens.** SwiftData tells `Mirror.swift` before each save what is new, changed or deleted, and `Mirror` sends it. `ProfileKeeper`, in the same file, does this for the answers and the settings.
- A new model needs two things: a table in `supabase.sql`, and `Mirrored` in `Rows.swift`.
- `WaterLog` has no id: its key is the day. The other four models get a `remoteID` in the code below.
- A day is a number in the app (`20270101`) and a date in the table (`2027-01-01`). `DayKey.text` changes it. It is the day on the person's phone, so never work it out again from `logged_at`.
- Calories and grams of a food are the totals for the servings. Water is counted in glasses of 250 ml, and a weight is always in kilograms, also when the app shows pounds.
- A food row that could not be sent, because there was no connection, goes up the next time that food changes. If your app reads the tables one day, send the rows of the last days again at the start.
- "Load sample data (debug)" in Settings saves about 250 rows, and with your keys in place they go to your database. It is only in debug builds.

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

    /// Sends in the background, one piece of work after the other, so a delete never overtakes the save before it.
    static func queue(_ work: @escaping () async throws -> Void) {
        let before = last
        last = Task {
            await before?.value
            try? await work()
        }
    }

    private static var last: Task<Void, Never>?

    /// "Delete everything": the user, and with it every row.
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
    let name, goal, gender, active, workouts, eating, hard_meal: String
    let age: Int?
    let height_cm: Double?
    let avoid, snack_triggers, learning, read_lessons: [String]
    let snacks, uses_pounds, shows_water, shows_activity, fasting_on: Bool
    let daily_calories: OrNull<Int>
    let water_goal, fasting_hours: Int
    let breakfast_reminder, lunch_reminder, dinner_reminder: OrNull<String>
}

extension AppModel {
    /// The answers and the settings. The health question is not here. The app also leaves out what would give that answer
    /// away: the target weight, the pace, and the calories it suggests. `daily_calories` is only a goal the person set.
    var profileRow: ProfileRow {
        ProfileRow(
            name: answers.name, goal: answers.goal.rawValue, gender: answers["gender"] ?? "", active: answers["active"] ?? "",
            workouts: answers["workouts"] ?? "", eating: answers["eating"] ?? "", hard_meal: answers["hardMeal"] ?? "",
            age: answers.age, height_cm: answers.heightCm,
            avoid: answers.selections("avoid").sorted(), snack_triggers: answers.selections("triggers").sorted(),
            learning: answers.selections("learning").sorted(), read_lessons: readLessons.sorted(),
            snacks: answers.snacks, uses_pounds: usesPounds, shows_water: showsWater, shows_activity: showsActivity, fasting_on: fastingEnabled,
            daily_calories: OrNull(calorieTarget), water_goal: waterGoal, fasting_hours: fastingHours,
            breakfast_reminder: OrNull(reminders.time(.breakfast)), lunch_reminder: OrNull(reminders.time(.lunch)), dinner_reminder: OrNull(reminders.time(.dinner))
        )
    }
}

private extension MealReminders {
    /// "08:00", or nil when that meal has no reminder.
    func time(_ meal: Meal) -> String? {
        self[meal].isOn ? String(format: "%02d:%02d", self[meal].minutes / 60, self[meal].minutes % 60) : nil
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

/// A SwiftData model with a table in the database. `Mirror` sends every model that has this.
protocol Mirrored {
    static var table: String { get }
    /// The primary key of the table.
    static var key: String { get }
    var row: any Encodable & Sendable { get }
    /// What finds this row again, to delete it.
    var match: [String: String] { get }
}

nonisolated struct FoodLogRow: Encodable, Sendable {
    let id: UUID
    let day, meal, name, serving: String
    let servings: Double
    let calories: Int
    let protein, carbs, fat: Double
    let fiber, sugars, saturated_fat, sodium: OrNull<Double>
    let logged_at: Date
}

extension FoodLog: Mirrored {
    static let table = "food_logs", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable {
        FoodLogRow(id: remoteID, day: DayKey.text(day), meal: mealID, name: name, serving: serving, servings: servings, calories: calories,
                   protein: protein, carbs: carbs, fat: fat, fiber: OrNull(fiber), sugars: OrNull(sugars),
                   saturated_fat: OrNull(saturatedFat), sodium: OrNull(sodium), logged_at: createdAt)
    }
}

nonisolated struct SavedFoodRow: Encodable, Sendable {
    let id: UUID
    let name, serving: String
    let calories: Int
    let protein, carbs, fat: Double
    let saved_at: Date
}

extension SavedFood: Mirrored {
    static let table = "saved_foods", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable {
        SavedFoodRow(id: remoteID, name: name, serving: serving, calories: calories, protein: protein, carbs: carbs, fat: fat, saved_at: createdAt)
    }
}

nonisolated struct WaterRow: Encodable, Sendable {
    let day: String
    let glasses: Int
}

extension WaterLog: Mirrored {
    static let table = "water_logs", key = "user_id,day"
    var match: [String: String] { ["day": DayKey.text(day)] }
    var row: any Encodable & Sendable { WaterRow(day: DayKey.text(day), glasses: glasses) }
}

nonisolated struct ActivityRow: Encodable, Sendable {
    let id: UUID
    let day, name: String
    let minutes, calories: Int
    let logged_at: Date
}

extension ActivityLog: Mirrored {
    static let table = "activity_logs", key = "id"
    var match: [String: String] { ["id": remoteID.uuidString] }
    var row: any Encodable & Sendable {
        ActivityRow(id: remoteID, day: DayKey.text(day), name: name, minutes: minutes, calories: calories, logged_at: createdAt)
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
    var row: any Encodable & Sendable { WeightRow(id: remoteID, weighed_at: date, kg: kg) }
}

extension DayKey {
    /// 20270101 as "2027-01-01", the way a date column wants it.
    static func text(_ key: Int) -> String {
        String(format: "%04d-%02d-%02d", key / 10_000, key / 100 % 100, key % 100)
    }
}
```

**New file `Sources/Services/Mirror.swift`**

```swift
import SwiftData
import SwiftUI

/// Sends what the app saves. SwiftData says just before each save what is new, changed or deleted, so the screens
/// do not have to know about the database. A new model only needs `Mirrored`, in `Rows.swift`.
final class Mirror: NSObject {
    /// Off while "Delete everything" empties the phone: the database has deleted the rows already.
    static var isOn = true

    func start() {
        NotificationCenter.default.addObserver(self, selector: #selector(willSave), name: ModelContext.willSave, object: nil)
    }

    @objc private func willSave(_ notification: Notification) {
        guard Self.isOn, let context = notification.object as? ModelContext else { return }
        for model in context.insertedModelsArray {
            if model is FoodLog { Analytics.track("food_logged") }
            if model is WeightEntry { Analytics.track("weight_added") }
        }
        for case let model as any Mirrored in context.insertedModelsArray + context.changedModelsArray { send(model) }
        for case let model as any Mirrored in context.deletedModelsArray { remove(model) }
    }

    /// The values are read now, because the model may be gone before its turn.
    private func send<Model: Mirrored>(_ model: Model) {
        let row = model.row
        Backend.queue { try await Backend.save(row, in: Model.table, key: Model.key) }
    }

    private func remove<Model: Mirrored>(_ model: Model) {
        let match = model.match
        Backend.queue { try await Backend.delete(from: Model.table, matching: match) }
    }
}

/// Sends the answers and the settings when the quiz is done, each time one of them changes, and once at every start.
struct ProfileKeeper: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Color.clear.onChange(of: model.funnel == .quiz ? nil : model.profileRow, initial: true) { _, row in
            guard let row else { return }
            Backend.queue { try await Backend.save(row, in: "profiles", key: "user_id") }
        }
    }
}
```

**Change `Sources/BiteCountApp.swift`**

```diff
--- a/Sources/BiteCountApp.swift
+++ b/Sources/BiteCountApp.swift
@@ -7,4 +7,5 @@ struct BiteCountApp: App {
     @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
     @State private var notifications = NotificationPresenter()
+    @State private var mirror = Mirror()
 
     var body: some Scene {
@@ -13,4 +14,10 @@ struct BiteCountApp: App {
                 .environment(model)
                 .environment(store)
+                .background { ProfileKeeper().environment(model) }
+                .task {
+                    Analytics.track("app_opened")
+                    mirror.start()
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
                 .task {
                     notifications.install()
```

**Change `Sources/Data/FoodLog.swift`**

```diff
--- a/Sources/Data/FoodLog.swift
+++ b/Sources/Data/FoodLog.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class FoodLog {
+    /// The id of this row in Supabase. It never changes.
+    var remoteID = UUID()
     /// Local calendar day as `yyyymmdd` (see `DayKey`), so a late snack stays on the day it was eaten.
     var day: Int
```

**Change `Sources/Data/SavedFood.swift`**

```diff
--- a/Sources/Data/SavedFood.swift
+++ b/Sources/Data/SavedFood.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class SavedFood {
+    /// The id of this row in Supabase. It never changes.
+    var remoteID = UUID()
     var name: String
     var serving: String
```

**Change `Sources/Data/ActivityLog.swift`**

```diff
--- a/Sources/Data/ActivityLog.swift
+++ b/Sources/Data/ActivityLog.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class ActivityLog {
+    /// The id of this row in Supabase. It never changes.
+    var remoteID = UUID()
     var day: Int
     var name: String
```

**Change `Sources/Data/WeightEntry.swift`**

```diff
--- a/Sources/Data/WeightEntry.swift
+++ b/Sources/Data/WeightEntry.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class WeightEntry {
+    /// The id of this row in Supabase. It never changes.
+    var remoteID = UUID()
     var date: Date
     var kg: Double
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -124,9 +124,21 @@ struct SettingsView: View {
     }
 
+    /// The database first: nobody may think that everything is gone while it is not.
     private func deleteAll() {
-        try? SampleData.deleteAll(in: context)
-        Reminders.cancelAll()
-        dismiss()
-        model.deleteEverything()
+        Task {
+            do {
+                try await Backend.deleteAccount()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+                return
+            }
+            Analytics.track("data_deleted")
+            Mirror.isOn = false
+            try? SampleData.deleteAll(in: context)
+            Mirror.isOn = true
+            Reminders.cancelAll()
+            dismiss()
+            model.deleteEverything()
+        }
     }
 }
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

In this app that button is "Delete everything" in Settings (`SettingsView.deleteAll`). The change above makes it delete in the database first. Without a connection it deletes nothing and says so.

**Check:** finish the quiz: `profiles` has one row, and `weight_entries` has the weight from the quiz. Log a banana: `food_logs` has a row. Change it to 2 servings: the same row changes. Take it out: the row is gone.
Tap "Delete everything": all your rows are gone, and the user too.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 17 steps in `QuizSteps.all`. Each one sends `onboarding_step_viewed`, and each question also sends `question_answered`. A question about the person, the body, health or food only sends `given`.

| Step | `step_id` | What it says | Answers | In Mixpanel | Saved in `profiles` as |
|---|---|---|---|---|---|
| 1 | `welcome` | One donut a day | | | |
| 2 | `name` | The person's name; it may be skipped | typed | `given` | `name` |
| 3 | `goal` | What do you want to do? | `lose`, `recomp`, `muscle`, `healthy` | `given` | `goal` |
| 4 | `gender` | Which one fits you? | `female`, `male`, `nonbinary`, `private` | `given` | `gender` |
| 5 | `body` | Age, height and weight | numbers | `given` | `age`, `height_cm`, `uses_pounds`; the weight goes to `weight_entries` |
| 6 | `conditions` | Does one of these apply to you? | ids, more than one | `given` | **never** |
| 7 | `target` | The weight the person wants, and the pace | numbers | **nothing at all** | **never** |
| 8 | `active` | How is a normal day? | `seated`, `active` | `given` | `active` |
| 9 | `workouts` | How often do you work out? | `none`, `less`, `1-2`, `3-5`, `6-7` | `given` | `workouts` |
| 10 | `eating` | How do you eat? | `all`, `pescatarian`, `vegetarian`, `vegan` | `given` | `eating` |
| 11 | `avoid` | Is there food you avoid? | `none`, `gluten`, `dairy`, `nuts`, `egg`, `fish`, `soy`, more than one | `given` | `avoid` |
| 12 | `hardMeal` | Which meal is the hardest to keep in hand? | `breakfast`, `lunch`, `dinner` | the answer | `hard_meal` |
| 13 | `snacking` | Do you eat between meals? | `yes`, `no` | `given` | `snacks` |
| 14 | `triggers` | What makes you reach for a snack? | `hunger`, `boredom`, `stress`, `seeingfood`, `strongemotions`, more than one | `given` | `snack_triggers` |
| 15 | `extras` | What else goes on your day page? | `water`, `activity`, `fasting`, `none`, more than one | the answer | `shows_water`, `shows_activity`, `fasting_on` |
| 16 | `learning` | What would you like to know more about? | ids of `LessonTopic.swift`, more than one | the answer | `learning` |
| 17 | `plan` | Your donut | | | |

- **Step 7 is silent on purpose.** People with some answers in step 6 do not see it. An event for it would tell Mixpanel who they are. In your funnel go from step 6 straight to step 8.
- Step 14 only shows after "yes" in step 13. Leave it out of the funnel, or make a second one.
- Going back sends a step again. Mixpanel's funnel counts each person once.
- "Change my answers" in the app uses the same pages. It sends only `answers_changed`, so it does not touch your funnel.
- To drop a page, take it out of `QuizSteps.all`. The numbers of the steps after it then change, so build your reports with `step_id`.

After step 17 come the plans, the welcome price, the mealtimes and the first bite.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `BiteCountApp.swift` | |
| `onboarding_started` | Step 1 shows | `KitchenView.swift` | |
| `onboarding_step_viewed` | A step shows | `KitchenView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `KitchenView.next()` | `step`, `question`, `answer` |
| `onboarding_completed` | The last step is done | `KitchenView.finish()` | |
| `answers_changed` | "Change my answers" is finished | `KitchenView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts. The app has none today | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `premium_asked` | Something locked is tapped, or "See Premium" | `PaywallSheet.swift` | `lock` (`general`, `lesson`, `recipe`, `week`, `nutrients`, `longFast`) |
| `reminder_set` | "Remind me" on the page with the mealtimes | `MealtimesPage.swift` | `on`, `meals` (how many) |
| `food_logged` | A food goes into the log. **The main action of this app** | `Mirror.swift` | none, on purpose |
| `weight_added` | A weight is saved, also the one from the quiz | `Mirror.swift` | none, on purpose |
| `fast_started` | "Start now" on the fasting card | `FastingCard.swift` | `hours` |
| `lesson_finished` | "Done" under a lesson, the first time | `LessonSheet.swift` | |
| `tab_opened` | A tab is chosen | `MainView.swift` | `tab` (`today`, `coach`, `me`) |
| `data_deleted` | "Delete everything" | `SettingsView.swift` | |

`premium_asked` tells you which lock makes people look at the plans. Put it in a funnel with `purchase_completed`.

**Never send** to Mixpanel: the name, gender, age, height, a weight, the goal, the health question, what somebody eats or avoids, calories, the name of a food, or which lesson was read.

**What Superwall gets:** one word, `has_welcome_price`, which is true or false. The paywall needs it for the plan list. Nothing about the person goes there.

### The code

`Analytics.swift` is there since step 2, and the events of the quiz, the paywall, the log and the delete button came with steps 2 and 3. Now add the other four.

**Change `Sources/Features/Kitchen/MealtimesPage.swift`**

```diff
--- a/Sources/Features/Kitchen/MealtimesPage.swift
+++ b/Sources/Features/Kitchen/MealtimesPage.swift
@@ -47,4 +47,5 @@ struct MealtimesPage: View {
             let permission = await Reminders.requestPermission()
             isAsking = false
+            Analytics.track("reminder_set", ["on": permission == .granted, "meals": MealReminders.meals.filter { model.reminders[$0].isOn }.count])
             if permission == .granted { return onNext() }
             model.reminders.turnOff()
```

**Change `Sources/Features/Fasting/FastingCard.swift`**

```diff
--- a/Sources/Features/Fasting/FastingCard.swift
+++ b/Sources/Features/Fasting/FastingCard.swift
@@ -22,5 +22,9 @@ struct FastingCard: View {
                     .font(Theme.Typeface.callout)
                     .foregroundStyle(Theme.body)
-                Button("Start now") { model.fastStart = .now }.buttonStyle(.strongChip)
+                Button("Start now") {
+                    model.fastStart = .now
+                    Analytics.track("fast_started", ["hours": model.fastingHours])
+                }
+                .buttonStyle(.strongChip)
             }
         }
```

**Change `Sources/Features/Coach/LessonSheet.swift`**

```diff
--- a/Sources/Features/Coach/LessonSheet.swift
+++ b/Sources/Features/Coach/LessonSheet.swift
@@ -35,4 +35,5 @@ struct LessonSheet: View {
         } foot: {
             Button(model.readLessons.contains(lesson.id) ? "Close" : "Done") {
+                if !model.readLessons.contains(lesson.id) { Analytics.track("lesson_finished") }
                 withAnimation(Motion.step) { _ = model.readLessons.insert(lesson.id) }
                 dismiss()
```

**Change `Sources/Features/Main/MainView.swift`**

```diff
--- a/Sources/Features/Main/MainView.swift
+++ b/Sources/Features/Main/MainView.swift
@@ -45,5 +45,8 @@ struct MainView: View {
         .background { RemindersKeeper(today: model.today) }
         .sheet(item: $adding) { AddFoodSheet(meal: $0.meal, day: $0.day) }
-        .onChange(of: tab) { _, next in visited.insert(next) }
+        .onChange(of: tab) { _, next in
+            visited.insert(next)
+            Analytics.track("tab_opened", ["tab": String(describing: next)])
+        }
         // A new day starts on its own page, also when the app stayed open over midnight.
         .onChange(of: model.today) { day = nil }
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `food_logged`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallSheet.swift` show only `DashboardPaywall`. Then delete `PaywallPage.swift`, `OfferPage.swift` and `PlanRow.swift`, with their two cases in `KitchenView.swift`, and the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. Keep `PaywallConfig.title` and `PremiumLock.swift` (the titles of the new paywall) and `LegalLine.swift` (the first page shows it). From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
