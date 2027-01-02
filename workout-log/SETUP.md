# Make Setlog yours: accounts, database, events and paywall

Setlog runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Setlog -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $29.99 | `$rc_annual` |
| Weekly | `pro_weekly` | subscription | 1 week | none | $2.49 | `$rc_weekly` |

Put both in one subscription group. The free trial is on the **yearly** plan, as an introductory offer. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.
Take a trial of at least 4 days: page 2 of the paywall promises a reminder 2 or 3 days before the end.

**Check:** both say *Ready to Submit*, and the yearly one shows its introductory offer.

## 2. Superwall: the real paywall

Today `PaywallView.swift` and `PaywallSheet.swift` draw the paywall, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your Superwall account and looks the same.
It is a **soft** paywall with three pages after the onboarding: the offer, the reminder and the plans. The X on each page opens the app on the free plan. From a locked part of the app, only the plans open.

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

This paywall is always dark, so the pictures have no light and dark pair. The prompt makes **two** paywalls: "Setlog offer" with the three pages, and "Setlog plans" with the last page alone. Publish both.

5. Make two campaigns, one for each placement below. Each gets its own paywall, for everyone without the `pro` entitlement, at 100%.

| Placement | Campaign and paywall | When it shows | In the code |
|---|---|---|---|
| `onboarding_complete` | "After onboarding": Setlog offer | After the onboarding, as a full page, until it is closed once | `PaywallView.swift`, from `RootView.swift` |
| `locked_content` | "Locked": Setlog plans | "Unlock" on the next workout on Home, the locked bodygraph on Ranks, and "Pro" on Profile, as a sheet | `PaywallSheet.swift`, from `MainView.swift` |

What is free and what is Pro does not change, and there is no daily limit:

- **Free:** logging workouts, all routines, exercises, records, ranks, quests, meals, weigh-ins and the history.
- **Pro:** the next workout on Home, the ranked bodygraph, and the gold ring around the avatar.

**After a purchase** the app shows "Welcome to Pro" and a short tour, and after the X only "Welcome". `WelcomeView` decides this once. So `DashboardPaywall` sets `AppModel.entitled` before it closes: keep that line.

**The reminder stays a promise of the app.** On page 2 a person picks 2 or 3 days. The paywall sets the user attribute `reminder_days`, and `SuperwallPurchaseService` keeps the choice in `AppModel.trialReminderDays`.
When the trial starts, the app asks for notifications and plans its own. Do not also switch on a trial notification in Superwall, or people get two.

**The picture on page 1 is made on the phone.** It shows the person's own body map, name and avatar. Superwall should not know any of these, so the app draws them as one picture (`DashboardPaywall.picture`) and hands it to the paywall as a [local resource](https://superwall.com/docs/ios/guides/local-resources) with the id `offer-you`.
The paywall reads it from the phone; only the id goes to Superwall. This takes one more round:

1. Build the paywall with `setup/paywall/offer-you.png` in that place, and publish it.
2. Connect the app as below, run it on your iPhone and finish the onboarding, so that the paywall opens once.
3. In the editor choose [the local resource](https://superwall.com/docs/dashboard/dashboard-creating-paywalls/paywall-editor-local-resources) `offer-you` for that image, keep the uploaded one as the fallback, and publish again.

The editor always shows the fallback. Only your iPhone shows the real one.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = FF7A3D
 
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
   Setlog:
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
    /// Holds the reminder days that the person picks on the paywall. `PurchaseStore` sets it.
    weak var model: AppModel?
    private let options = SuperwallOptions()
    private var onChange: (Bool) -> Void = { _ in }

    var supportsDashboardPaywall: Bool { true }

    /// Superwall is configured here, before the first screen, because `Superwall.shared` stops the app without it.
    init(apiKey: String) {
        // `prepare` loads the paywalls, once the picture of page one can be drawn.
        options.paywalls.shouldPreload = false
        Superwall.configure(apiKey: apiKey, options: options)
        Superwall.shared.delegate = self
    }

    /// Draws the picture of page one and loads the paywalls, so they open without a wait.
    func prepare(for model: AppModel) {
        // The paywall loads this picture from the phone. The body, the name and the avatar never go to Superwall.
        options.localResources["offer-you"] = DashboardPaywall.picture(of: model.profile)
        Superwall.shared.setUserAttributes(["reminder_days": model.trialReminderDays])
        Superwall.shared.preloadPaywalls(forPlacements: ["onboarding_complete", "locked_content"])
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
    func purchase(_ planID: PlanID) async throws -> Bool { false }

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

    /// "When works best?" on the paywall: 2 or 3 days before the trial ends.
    func userAttributesDidChange(newAttributes: [String: Any]) {
        // The paywall can send the number as a number or as text.
        guard let value = newAttributes["reminder_days"], let days = Double("\(value)").map({ Int($0) }),
              PaywallConfig.reminderChoices.contains(days) else { return }
        model?.trialReminderDays = days
    }

    func handleSuperwallEvent(withInfo eventInfo: SuperwallEventInfo) {
        switch eventInfo.event {
        case .paywallOpen(let paywall):
            Analytics.track("paywall_viewed", ["placement": paywall.presentedByPlacementWithName ?? "", "paywall_name": paywall.name])
        case .paywallDecline(let paywall):
            Analytics.track("paywall_dismissed", ["placement": paywall.presentedByPlacementWithName ?? ""])
        case .freeTrialStart(let product, _):
            Analytics.track("trial_started", ["plan": product.productIdentifier])
            startTrial(days: product.trialPeriodDays)
        case .subscriptionStart(let product, _):
            Analytics.track("purchase_completed", ["plan": product.productIdentifier])
            startTrial(days: 0)
        case .restoreComplete:
            Analytics.track("restore_completed")
            startTrial(days: 0)
        default:
            break
        }
    }

    /// The Pro tour reads the length of the trial (0 when there is none). Then the reminder that the paywall promised.
    private func startTrial(days: Int) {
        UserDefaults.standard.set(days, forKey: PaywallConfig.trialStartedKey)
        guard days > 0, let daysBefore = model?.trialReminderDays else { return }
        Task {
            guard await Reminders.requestAuthorization() else { return }
            await Reminders.scheduleTrialReminder(daysBefore: daysBefore, trialDays: days)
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
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        ZStack {
            HeroBackdrop()
            ProgressView()
            if isReady {
                // The app has a `PaywallView` of its own, so this one is called by its full name.
                SuperwallKit.PaywallView(
                    placement: placement,
                    onRequestDismiss: { _, result in close(after: result) },
                    onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            store.preparePaywall()
            isReady = true
        }
    }

    /// Buyers get the Pro tour, so the app must know about the purchase before the paywall is gone.
    private func close(after result: PaywallResult) {
        if result != .declined { model.entitled = true }
        onClose()
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.md) {
            PlansUnavailable { attempt += 1 }
            Button("Not now", action: onClose)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
                .frame(minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { HeroBackdrop() }
    }
}

extension DashboardPaywall {
    /// The body map over the rank card, 362 points wide, as `OfferPage` shows them.
    static func picture(of profile: Profile) -> UIImage? {
        let renderer = ImageRenderer(content: VStack(spacing: Theme.Spacing.xl) {
            HStack(spacing: Theme.Spacing.md) {
                ForEach([true, false], id: \.self) { isFront in
                    let figure = isFront ? BodyFigure.front(profile.sex) : .back(profile.sex)
                    BodyFigureView(figure: figure, light: 1) { $0 == .legs ? Theme.bodyBase : Theme.accent }
                        .aspectRatio(figure.size, contentMode: .fit)
                        .frame(height: Theme.Size.bodyMap)
                }
            }
            RankPreviewCard(name: profile.displayName, avatarAsset: profile.avatarAsset)
        }
        .frame(width: 362)
        .environment(\.colorScheme, .dark))
        renderer.scale = 3
        return renderer.uiImage
    }
}
```

This file is in the app already. Replace all of it.

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -31,5 +31,5 @@ struct Plan: Identifiable, Hashable {
 }
 
-/// What a store backend provides. `MockPurchaseService` and `RevenueCatPurchaseService` implement it;
+/// What a store backend provides. `MockPurchaseService` and `SuperwallPurchaseService` implement it;
 /// screens only talk to `PurchaseStore`.
 protocol PurchaseService: AnyObject {
@@ -42,19 +42,14 @@ protocol PurchaseService: AnyObject {
     /// The entitlement after restoring.
     func restore() async throws -> Bool
-    /// True when the paywall designed in the RevenueCat dashboard can be shown.
+    /// True when the paywall designed in the Superwall dashboard can be shown.
     var supportsDashboardPaywall: Bool { get }
 }
 
 enum PurchaseServiceFactory {
-    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
+    /// Superwall when its key is set, the practice paywall otherwise.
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
 
@@ -26,4 +26,6 @@ final class PurchaseStore {
     func start(model: AppModel) async {
         self.model = model
+        superwall?.model = model
+        if model.onboardingDone { preparePaywall() }
         service.configure { [weak model] entitled in
             model?.entitled = entitled
@@ -35,4 +37,12 @@ final class PurchaseStore {
     }
 
+    /// Loads the paywall ahead of time. Call it when the questions are answered: its first page shows the person.
+    func preparePaywall() {
+        guard let model, !model.entitled else { return }
+        superwall?.prepare(for: model)
+    }
+
+    private var superwall: SuperwallPurchaseService? { service as? SuperwallPurchaseService }
+
     func loadPlans() async {
         isLoadingPlans = true
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -3,6 +3,6 @@ import SwiftUI
 /// The soft onboarding paywall in three pages on the violet backdrop: the free-days offer, the trial
 /// reminder choice, then the plans. An X on each page lets the user in without buying. Without a trial
-/// on any plan the reminder page is skipped. With a RevenueCat key and `PaywallConfig.style ==
-/// .revenueCat` the dashboard paywall is shown instead, with the same X.
+/// on any plan the reminder page is skipped. With a Superwall key the dashboard paywall is shown instead,
+/// with an X of its own.
 struct PaywallView: View {
     @Environment(AppModel.self) private var model
@@ -17,9 +17,7 @@ struct PaywallView: View {
         Group {
             if store.showsDashboardPaywall {
-                DashboardPaywall()
-                    .overlay(alignment: .topLeading) {
-                        PaywallCloseButton(action: close)
-                            .padding(.horizontal, Theme.Spacing.sm)
-                    }
+                DashboardPaywall(placement: "onboarding_complete") {
+                    if !model.entitled { close() }
+                }
             } else {
                 pages
```

**Change `Sources/Features/Paywall/PaywallSheet.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallSheet.swift
+++ b/Sources/Features/Paywall/PaywallSheet.swift
@@ -11,9 +11,5 @@ struct PaywallSheet: View {
         Group {
             if store.showsDashboardPaywall {
-                DashboardPaywall()
-                    .overlay(alignment: .topLeading) {
-                        PaywallCloseButton { dismiss() }
-                            .padding(Theme.Spacing.sm)
-                    }
+                DashboardPaywall(placement: "locked_content") { dismiss() }
             } else {
                 ScrollView {
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. Finish the onboarding with your own name: page 1 shows that name and the avatar you picked. The X opens the app, and "Unlock" on Home opens the plans alone, in a sheet.
Pick 3 days and buy the yearly plan with a sandbox tester: "Welcome to Pro" comes, and then the question about notifications. In the sandbox a trial runs faster than in real life, so the reminder still waits four real days.

## 3. Supabase: your database

Setlog keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Privacy

These rows say a lot about a person: sex, age, height, body weight and the weight they want, what they eat, and when they train. In many countries this is health data, with stricter rules.

- Name all of it in your privacy policy and in App Store Connect › App Privacy, under *Health & Fitness* and *Contact Info* (the name), before you send the first row.
- Ask the person before you send it, and say why: the data is there again on a new phone.
- Leave out what you do not need. A column that you take out of `ProfileRow` stays empty, and the app works the same. Good ones to start with: `blockers`, `diet`, `attribution` and `other_apps`.
- The onboarding takes people from 13 years. For people under 16 some countries want the yes of a parent. If you do not want that, raise the lowest age in the app.

### Promises to change first

Setlog does not tell people that their data stays on the phone, so there are no words to change in the app or on the paywall. Your privacy policy and App Store Connect › App Privacy must still say what you now keep.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers and settings of one person | `user_id` | `AppModel`, `Profile` | `OnboardingView.finish()`, then when one of them changes, see below | with the user |
| `custom_exercises` | An exercise that the person made | `user_id`, `slug` | `CustomExercise` | `ExercisePickerView.create()` | with the user |
| `routines` | A list of exercises with a name | `id` | `Routine` | `RoutineActions.save()` and `StarterSeeder.swift` | `RoutineActions.delete()` |
| `routine_entries` | One exercise in a routine | `routine_id`, `position` | `RoutineEntry` | with its routine | with its routine |
| `workouts` | A finished workout | `id` | `Workout` | `WorkoutActions.finish()`, and after a change in the history | `WorkoutActions.delete()` |
| `workout_sets` | One checked set | `workout_id`, `position` | `WorkoutSet` | with its workout | with its workout |
| `meals` | One meal | `id` | `Meal` | `MealForm.save()` | `NutritionView.delete()` |
| `body_weight_entries` | One weigh-in | `id` | `BodyWeightEntry` | `WeighInSheet.save()` and `OnboardingView.finish()` | `BodyWeightView.delete()` |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

**How the rows hang together.** The database follows the same delete rules as the app:

- Delete a routine: its entries go too. Its past workouts stay, with an empty `routine_id`.
- Delete a workout: its sets go too.
- A routine or a workout of another person cannot be used: the links check the owner.

**What to know before you write code**

- `Routine` and `Workout` get a `remoteID` in the code below. `Meal` and `BodyWeightEntry` need one too, in the same way, before you send them. `CustomExercise` has its `slug`, and an entry or a set is found by its place.
- The parent goes first. A workout points to its routine, so `Backend.save` sends the routine, then the workout, then the sets. That also brings back a routine that is missing in the database.
- An open workout stays on the phone. It is sent when it is finished.
- `completed` and `isPR` of a set are no columns. A finished workout only has checked sets, and the app works the records out again from all sets (`RecordMath`).
- `exercise_id` is an id of `ExerciseLibrary.swift`, such as `bench-press`, or the `slug` of a custom exercise. Never change an id of the library after your release.
- Weights are always kilograms, also when the app shows pounds.

**Save the profile again** with `model.profileRow()` when one of these changes: a setting in `SettingsView.swift` or `RemindersSheet.swift`, the avatar in `AvatarPicker.swift`, the name in `ProfileView.swift`, a claimed quest in `QuestsView.swift`, or a new weigh-in.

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

    /// Saves a list that belongs to one row, such as the sets of a workout, and removes what is left over from a longer list.
    /// Every row has its place in `position`, from 0.
    static func save(list rows: [some Encodable & Sendable], in table: String, of parent: String, id: UUID) async throws {
        guard let client, try await userID() != nil else { return }
        if !rows.isEmpty { try await client.from(table).upsert(rows, onConflict: "\(parent),position").execute() }
        try await client.from(table).delete().eq(parent, value: id).gte("position", value: rows.count).execute()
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

    /// "Delete all data": the user, and with it every row.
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
    let name, experience, goal: String
    let attribution, other_apps: String?
    let sex: String
    let age: Int
    let height_cm, weight_kg, target_kg: Double
    let pace_weeks, avatar: Int
    let blockers: [String]
    let diet, location: String
    let equipment, last_muscles: [String]
    let duration_minutes, days_per_week: Int
    let specific_days: [Int]
    let reminder_minutes: Int
    /// Nil is not sent, so a later save keeps the first date.
    let onboarding_done_at: Date?
    let appearance, units: String
    let rest_seconds, weekly_goal: Int
    let reminders_on: Bool
    let trial_reminder_days: Int
    let pro_border: Bool
    let coins, bonus_xp: Int
    let claimed_quests: [String]
}

extension AppModel {
    /// The answers and the settings. Save it when the onboarding ends, and again when one of them changes.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        let profile = profile
        return ProfileRow(
            name: profile.name, experience: profile.experience, goal: profile.goal.rawValue,
            attribution: answer(ProfileKey.attribution), other_apps: answer(ProfileKey.otherApps),
            sex: profile.sex.rawValue, age: profile.age,
            height_cm: profile.heightCm, weight_kg: profile.weightKg, target_kg: profile.targetKg,
            pace_weeks: profile.paceWeeks, avatar: profile.avatar,
            blockers: OnboardingAnswers.list(answer(ProfileKey.blockers)), diet: profile.diet, location: profile.location,
            equipment: profile.equipment, last_muscles: profile.lastMuscles.map(\.rawValue),
            duration_minutes: profile.durationMinutes, days_per_week: profile.daysPerWeek, specific_days: profile.specificDays,
            reminder_minutes: profile.reminderMinutes, onboarding_done_at: onboardingDoneAt,
            appearance: appearance.rawValue, units: units.rawValue, rest_seconds: restSeconds, weekly_goal: weeklyGoalOverride,
            reminders_on: remindersOn, trial_reminder_days: trialReminderDays, pro_border: proBorder,
            coins: coins, bonus_xp: bonusXP, claimed_quests: claimedQuests
        )
    }
}

/// Sends `null` for an empty value. Without it a cleared weight, or a deleted routine, would stay in the database.
nonisolated struct OrNull<Value: Encodable & Sendable>: Encodable, Sendable {
    let value: Value?

    init(_ value: Value?) { self.value = value }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        if let value { try container.encode(value) } else { try container.encodeNil() }
    }
}

nonisolated struct RoutineRow: Encodable, Sendable {
    let id: UUID
    let name: String
    let sort_order: Int
    let created_at: Date
}

nonisolated struct RoutineEntryRow: Encodable, Sendable {
    let routine_id: UUID
    let position: Int
    let exercise_id: String
    let target_sets: Int
}

nonisolated struct WorkoutRow: Encodable, Sendable {
    let id: UUID
    let routine_id: OrNull<UUID>
    let name: String
    let started_at, finished_at: Date
    let notes: String
}

nonisolated struct WorkoutSetRow: Encodable, Sendable {
    let workout_id: UUID
    let position: Int
    let exercise_id: String
    let exercise_position, set_number: Int
    let weight_kg: OrNull<Double>
    let reps: Int
}

extension Backend {
    /// A routine with its list.
    static func save(_ routine: Routine) {
        let (row, entries) = rows(of: routine)
        queue { try await send(row, entries) }
    }

    /// A finished workout with its sets. Its routine goes first, because the workout points to it.
    static func save(_ workout: Workout) {
        guard let finishedAt = workout.finishedAt else { return }
        let id = workout.remoteID
        let routine = workout.routine.map(rows)
        let row = WorkoutRow(
            id: id, routine_id: OrNull(routine?.0.id), name: workout.name, started_at: workout.startedAt,
            finished_at: finishedAt, notes: workout.notes
        )
        let sets = workout.orderedSets.enumerated().map { position, set in
            WorkoutSetRow(
                workout_id: id, position: position, exercise_id: set.exerciseID, exercise_position: set.exercisePosition,
                set_number: set.setNumber, weight_kg: OrNull(set.weightKg), reps: set.reps ?? 0
            )
        }
        queue {
            if let routine { try await send(routine.0, routine.1) }
            try await save(row, in: "workouts", key: "id")
            try await save(list: sets, in: "workout_sets", of: "workout_id", id: id)
        }
    }

    private static func rows(of routine: Routine) -> (RoutineRow, [RoutineEntryRow]) {
        let id = routine.remoteID
        let row = RoutineRow(id: id, name: routine.name, sort_order: routine.order, created_at: routine.createdAt)
        return (row, routine.orderedEntries.enumerated().map { position, entry in
            RoutineEntryRow(routine_id: id, position: position, exercise_id: entry.exerciseID, target_sets: entry.targetSets)
        })
    }

    private static func send(_ row: RoutineRow, _ entries: [RoutineEntryRow]) async throws {
        try await save(row, in: "routines", key: "id")
        try await save(list: entries, in: "routine_entries", of: "routine_id", id: row.id)
    }
}
```

**Change `Sources/Data/Routine.swift`**

```diff
--- a/Sources/Data/Routine.swift
+++ b/Sources/Data/Routine.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class Routine {
+    /// The row's id in Supabase. It never changes.
+    var remoteID = UUID()
     var name: String
     var createdAt: Date
```

**Change `Sources/Data/Workout.swift`**

```diff
--- a/Sources/Data/Workout.swift
+++ b/Sources/Data/Workout.swift
@@ -5,4 +5,6 @@ import SwiftData
 @Model
 final class Workout {
+    /// The row's id in Supabase. It never changes.
+    var remoteID = UUID()
     var name: String
     var startedAt: Date
```

**Change `Sources/Data/RoutineActions.swift`**

```diff
--- a/Sources/Data/RoutineActions.swift
+++ b/Sources/Data/RoutineActions.swift
@@ -28,4 +28,6 @@ enum RoutineActions {
         do {
             try context.save()
+            Backend.save(target)
+            if routine == nil { Analytics.track("routine_created") }
             return true
         } catch {
@@ -36,6 +38,9 @@ enum RoutineActions {
     /// Past workouts logged from it stay in history.
     static func delete(_ routine: Routine, in context: ModelContext) {
+        let id = routine.remoteID.uuidString
         context.delete(routine)
         try? context.save()
+        // Its list goes with it in the database, and its past workouts stay there too.
+        Backend.queue { try await Backend.delete(from: "routines", matching: ["id": id]) }
     }
 }
```

**Change `Sources/Data/StarterSeeder.swift`**

```diff
--- a/Sources/Data/StarterSeeder.swift
+++ b/Sources/Data/StarterSeeder.swift
@@ -21,4 +21,5 @@ enum StarterSeeder {
                 item.routine = routine
             }
+            Backend.save(routine)
         }
         try? context.save()
```

**Change `Sources/Data/WorkoutActions.swift`**

```diff
--- a/Sources/Data/WorkoutActions.swift
+++ b/Sources/Data/WorkoutActions.swift
@@ -26,4 +26,5 @@ enum WorkoutActions {
         }
         try? context.save()
+        Analytics.track("workout_started", ["from": routine == nil ? "empty" : "routine"])
         return workout
     }
@@ -75,4 +76,6 @@ enum WorkoutActions {
         do {
             try context.save()
+            Backend.save(workout)
+            Analytics.track("workout_finished", ["from": workout.routine == nil ? "empty" : "routine"])
             return true
         } catch {
@@ -87,8 +90,10 @@ enum WorkoutActions {
         set.reps = reps
         remarkAll(in: context)
+        if let workout = set.workout { Backend.save(workout) }
     }
 
     /// Takes one set out of a finished workout, numbers the ones after it again and works the records out.
     static func removeSavedSet(_ set: WorkoutSet, in context: ModelContext) {
+        let workout = set.workout
         let siblings = set.workout?.sets.filter { $0.exercisePosition == set.exercisePosition && $0 != set } ?? []
         removeSet(set, in: context)
@@ -97,4 +102,5 @@ enum WorkoutActions {
         }
         remarkAll(in: context)
+        if let workout { Backend.save(workout) }
     }
 
@@ -102,4 +108,9 @@ enum WorkoutActions {
     /// record only against the one that is gone.
     static func delete(_ workout: Workout, in context: ModelContext) {
+        // An open workout was never sent, so there is nothing to remove.
+        if workout.finishedAt != nil {
+            let id = workout.remoteID.uuidString
+            Backend.queue { try await Backend.delete(from: "workouts", matching: ["id": id]) }
+        }
         context.delete(workout)
         remarkAll(in: context)
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -205,4 +205,6 @@ struct SettingsView: View {
             try? await Task.sleep(for: Motion.deleteAfterLeaving)
             DataWipe.deleteLogs(in: context)
+            Analytics.track("data_deleted")
+            Backend.queue { try await Backend.deleteAccount() }
         }
     }
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -143,4 +174,7 @@ struct OnboardingView: View {
         guard !model.onboardingDone else { return }
         modelContext.insert(BodyWeightEntry(kg: model.profile.weightKg))
+        Analytics.track("onboarding_completed")
+        let profile = model.profileRow(onboardingDoneAt: .now)
+        Backend.queue { try await Backend.save(profile, in: "profiles", key: "user_id") }
         model.onboardingDone = true
     }
```

The lines with `Analytics` are events of step 4. These five tables are ready. Write `meals`, `body_weight_entries` and `custom_exercises` in the same way.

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

In this app that button is "Delete all data" in Settings (`SettingsView.deleteAll`). On the phone it deletes workouts, meals and weigh-ins; routines, custom exercises and the answers stay there. In Supabase it deletes everything.
A routine goes up again when it is changed, or with the next workout made from it. If a person should be able to remove all of it from the phone too, add that before your release, and change the words of the button.

**Check:** finish the onboarding: `profiles` has one row, and `routines` has the starter routines with their `routine_entries`. Finish a workout: `workouts` has a row and `workout_sets` one row for each checked set.
Delete the routine: the workout is still there, with an empty `routine_id`. Delete the workout: its sets are gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 46 steps in `OnboardingStep`. Each one sends `onboarding_step_viewed`; the 20 with a question also send `question_answered`. The answer of a question about the person, the body, food or the goal is only sent as `given`.

| Step | `step_id` | What it says | Answers | In Mixpanel | Saved in `profiles` as |
|---|---|---|---|---|---|
| 1 | `welcome` | Lift. Rank up. Repeat. | | | |
| 2 | `featureRanks` | Reach your goals by climbing the ranks | | | |
| 3 | `featureBody` | See how every muscle stacks up | | | |
| 4 | `featurePlan` | Grow faster with a plan built around you | | | |
| 5 | `featureAllInOne` | Workouts and meals, in one place | | | |
| 6 | `hello` | Kip says hello | | | |
| 7 | `intro` | A few quick questions and we can get going. | | | |
| 8 | `name` | What should I call you? | typed | `given` | `name` |
| 9 | `experience` | How much have you trained before? | `never`, `beginner`, `intermediate`, `advanced` | `given` | `experience` |
| 10 | `goal` | What's your top goal right now? | `muscle`, `lose`, `consistent`, `ranks`, `stronger` | `given` | `goal` |
| 11 | `rightPlace` | You're in the right place | | | |
| 12 | `commit` | Tap and hold Kip to commit | | | |
| 13 | `welcomeSplash` | Welcome to Setlog | | | |
| 14 | `attribution` | How did you hear about us? | `friends`, `tiktok`, `instagram`, `facebook`, `youtube`, `app-store`, `other` | the answer | `attribution` |
| 15 | `otherApps` | Have you used other fitness apps before? | `yes`, `no` | the answer | `other_apps` |
| 16 | `goodHands` | Small, steady changes are easier to keep than crash plans. | | | |
| 17 | `sex` | I am… | `male`, `female` | `given` | `sex` |
| 18 | `age` | How old are you? | 13 to 99 | `given` | `age` |
| 19 | `height` | How tall are you? | a number | `given` | `height_cm` |
| 20 | `weight` | What do you weigh right now? | a number | `given` | `weight_kg` |
| 21 | `journeyOne` | This journey is all about you… | | | |
| 22 | `journeyTwo` | …so let's make sure you're really part of it. | | | |
| 23 | `avatarMeet` | Meet your avatar | | | |
| 24 | `avatarReflect` | A reflection of you | | | |
| 25 | `avatarOwn` | Make it yours | | | |
| 26 | `avatarPick` | Pick an avatar to start with. | 1 to 6 | `given` | `avatar` |
| 27 | `lookingGood` | Looking good | | | |
| 28 | `targetWeight` | What's your target weight? | a number | `given` | `target_kg` |
| 29 | `realistic` | What the target means | | | |
| 30 | `pace` | How fast do you want to reach your goal? | 4, 8, 12 or 16 weeks | `given` | `pace_weeks` |
| 31 | `blockers` | What usually gets in the way of your goals? | `consistency`, `eating`, `support`, `schedule`, `plan`, more than one | `given` | `blockers` |
| 32 | `gotYou` | Don't worry, we've got you | | | |
| 33 | `diet` | Do you follow a specific diet? | `classic`, `vegetarian`, `pescatarian`, `keto`, `vegan`, `paleo`, `mediterranean` | `given` | `diet` |
| 34 | `potential` | You have so much potential | | | |
| 35 | `location` | Where do you usually train? | `large-gym`, `small-gym`, `garage-gym`, `home`, `bodyweight` | the answer | `location` |
| 36 | `equipment` | Is this your equipment? | ids of `OnboardingConfig.swift`, more than one | `given` | `equipment` |
| 37 | `lastMuscles` | Which muscles did you train last? | `Chest`, `Back`, `Shoulders`, `Arms`, `Legs`, `Core`, more than one | `given` | `last_muscles` |
| 38 | `duration` | How long is a typical workout for you? | 15, 30, 45, 60 or 90 | the answer | `duration_minutes` |
| 39 | `frequency` | How many days a week do you train? | 1 to 7, or the days | the number of days | `days_per_week`, `specific_days` |
| 40 | `notifications` | Want a preview of your workout on training days? | a time | `on`, `denied`, `not_now` | `reminder_minutes`, `reminders_on` |
| 41 | `benefits` | Here's what you can do with Setlog | | | |
| 42 | `loader` | Setting everything up for you | | | |
| 43 | `plan` | Your plan is ready | | | |
| 44 | `nutritionTrack` | Food is a big part of your goal | | | |
| 45 | `nutritionLog` | Type what you ate and the calories. | | | |
| 46 | `nutritionRings` | Fill your rings each day | | | `onboarding_done_at` |

- Steps 12, 13 and 42 go on by themselves. Nobody decides anything there.
- "Skip" on steps 2 to 5 jumps to step 6, so the steps between are missing for these people. In your funnel, go from step 1 straight to step 6.
- Going back sends a step again. Mixpanel's funnel counts each person once.
- 46 steps are many. Look first at the three steps with the biggest loss. To drop a page, remove its line in `OnboardingStep.swift`; the numbers of the steps after it then change, so build your reports with `step_id`.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `SetlogApp.swift` | |
| `onboarding_started` | Step 1 shows | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | "Next" on a step with a question | `OnboardingView.swift` | `step`, `question`, `answer` |
| `onboarding_completed` | The last step is done | `OnboardingView.finish()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `workout_started` | A workout is opened | `WorkoutActions.start()` | `from` (`routine`, `empty`) |
| `workout_finished` | A workout is saved. **The main action of this app** | `WorkoutActions.finish()` | `from` (`routine`, `empty`) |
| `routine_created` | A person saves a new routine or a copy of one, not the starter ones | `RoutineActions.save()` | |
| `meal_added` | A new meal is saved | `MealForm.save()` | |
| `tab_opened` | A tab is chosen | `MainView.swift` | `tab` |
| `data_deleted` | "Delete everything logged" | `SettingsView.swift` | |

`workout_started` without `workout_finished` shows you who gives up in the middle of a workout.

**Never send** to Mixpanel: the name, sex, age, height, body weight or target weight, the training level, the goal, the diet, what gets in the way, which muscles were trained, weights and repetitions, records and ranks, what somebody ate, the notes of a workout, or the name of a routine, an exercise or a meal.

**What Superwall gets:** one word, `reminder_days`, which is 2 or 3. The paywall needs it for the line "In 5 days: reminder", and the app gets the choice of page 2 back through it. Nothing about the person goes there.
The body map on page 1 would tell the sex, and the card shows the name: both stay on the phone, in the picture `offer-you`. Do not turn them into user attributes.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/SetlogApp.swift`**

```diff
--- a/Sources/SetlogApp.swift
+++ b/Sources/SetlogApp.swift
@@ -15,4 +15,8 @@ struct SetlogApp: App {
                 .environment(navigator)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [Routine.self, RoutineEntry.self, Workout.self, WorkoutSet.self, CustomExercise.self,
```

**Change `Sources/MainView.swift`**

```diff
--- a/Sources/MainView.swift
+++ b/Sources/MainView.swift
@@ -30,4 +30,5 @@ struct MainView: View {
         }
         .sensoryFeedback(.selection, trigger: navigator.tab)
+        .onChange(of: navigator.tab) { _, tab in Analytics.track("tab_opened", ["tab": "\(tab)"]) }
         .fullScreenCover(isPresented: $navigator.showsWorkout) {
             WorkoutCover()
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -31,5 +31,13 @@ struct OnboardingView: View {
         .animation(Motion.reduced(Motion.dockUp, reduceMotion: reduceMotion), value: step.hasDock)
         .noticeAlert($notice)
-        .onAppear { flow.load(model.profile, units: model.units) }
+        .onAppear {
+            flow.load(model.profile, units: model.units)
+            Analytics.track("onboarding_started")
+        }
+        .onChange(of: step, initial: true) { _, step in
+            Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": "\(step)"])
+            // Every answer that the paywall's first page shows is in.
+            if step == .loader { store.preparePaywall() }
+        }
         .dynamicTypeSize(...DynamicTypeSize.accessibility2)
     }
@@ -107,7 +115,28 @@ struct OnboardingView: View {
         guard canContinue(flow.step) else { return }
         flow.save(into: model)
+        trackAnswer()
         flow.advance()
     }
 
+    /// What Mixpanel learns from a question. Everything about the person, the body and food is only "given".
+    private func trackAnswer() {
+        let profile = model.profile
+        let answer: String? = switch flow.step {
+        case .attribution: model.answer(ProfileKey.attribution)
+        case .otherApps: model.answer(ProfileKey.otherApps)
+        case .location: profile.location
+        case .duration: String(profile.durationMinutes)
+        case .frequency: String(profile.daysPerWeek)
+        case .name, .experience, .goal, .sex, .age, .height, .weight, .avatarPick, .targetWeight, .pace, .blockers, .diet,
+             .equipment, .lastMuscles: "given"
+        default: nil
+        }
+        if let answer { track(answer) }
+    }
+
+    private func track(_ answer: String) {
+        Analytics.track("question_answered", ["step": flow.step.rawValue + 1, "question": "\(flow.step)", "answer": answer])
+    }
+
     private func restore() {
         Task { notice = await store.restore() }
@@ -117,4 +146,5 @@ struct OnboardingView: View {
         flow.save(into: model)
         model.remindersOn = false
+        track("not_now")
         flow.advance()
     }
@@ -134,4 +164,5 @@ struct OnboardingView: View {
             }
             model.remindersOn = granted
+            track(granted ? "on" : "denied")
             flow.isWorking = false
             flow.advance()
```

**Change `Sources/Features/Nutrition/MealForm.swift`**

```diff
--- a/Sources/Features/Nutrition/MealForm.swift
+++ b/Sources/Features/Nutrition/MealForm.swift
@@ -122,4 +122,5 @@ struct MealForm: View {
                             proteinG: protein ?? 0, carbsG: carbs ?? 0, fatG: fat ?? 0)
             context.insert(meal)
+            Analytics.track("meal_added")
         case .edit(let meal):
             meal.slot = slot.rawValue
```

The change in `OnboardingView` also loads the paywall while the plan is made, so it opens without a wait. The events of a workout, a routine, the last step and the delete button are in the changes of step 3.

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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `workout_finished`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView.swift` and `PaywallSheet.swift` show only `DashboardPaywall`, and delete `OfferPage.swift`, `ReminderPage.swift`, `PaywallPage.swift`, `PlanOffer.swift`, `PlanDock.swift`, `PlanChoiceCard.swift`, `PlanCheckout.swift`, `PlanMath.swift`, `TrialTimeline.swift`, `PaywallCloseButton.swift` and `PaywallStyle.swift`, with the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. Keep `RankPreviewCard.swift` (the picture on page 1), `TrialBell.swift` and `MilestoneRow.swift` (the pages after the paywall), `PaywallTokens.swift`, and `PlansUnavailable.swift` (the new paywall shows it without a connection). In `PaywallConfig`, keep `trialStartedKey` and `reminderChoices`.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
