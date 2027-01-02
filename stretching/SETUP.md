# Make Lithe yours: accounts, database, events and paywall

Lithe runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Lithe -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Yearly | `pro_yearly` | subscription | 1 year | 7 days | $79.99 | `$rc_annual` |
| Monthly | `pro_monthly` | subscription | 1 month | none | $9.99 | `$rc_monthly` |

Put both in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** both say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the paywall is drawn by `PaywallPanel.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step the page comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app with the free classes.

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
| `onboarding_plan` | After "Your plan", before the reminder question | `OnboardingView.swift` |
| `locked_content` | A locked class or program, and "See Lithe Pro" in Settings | `PaywallView.swift`, opened from `ClassStart.swift`, `ProgramDetailView.swift` and `SettingsView.swift` |

What is free and what is Pro is in the app, not in Superwall: free has 7 of the 28 classes and the program Full Body Health (`isFree` in the catalog). Filters, photos and milestones are free for everybody.

Two things are different from the practice paywall. The room always has the light of the day. And the headline does not name the program or the class:
"Back Relief" or "Better Sleep" would tell Superwall something about a person's body, so the app sends only the kind (`your_program`, `program`, `class` or `everything`).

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
@@ -20,5 +20,8 @@ ACCENT_DARK = C08AD8
 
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
   Lithe:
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

First the file that sends events. The code of steps 2 and 3 already uses it. It sends nothing until you paste your Mixpanel token in step 4. Not using Mixpanel? Leave this file out, and every line with `Analytics.` too.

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

    /// Superwall is configured here, before the first screen, because `Superwall.shared` stops the app without it.
    init(apiKey: String) {
        Superwall.configure(apiKey: apiKey)
        Superwall.shared.delegate = self
    }

    /// The plans page comes from the Superwall dashboard.
    var supportsDashboardPaywall: Bool { true }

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

/// The paywall from the Superwall dashboard. It is soft: it closes from the X, after a purchase, and when the
/// dashboard decides to show no paywall. Without a connection it says so and offers another try.
struct DashboardPaywall: View {
    let placement: String
    let topic: PaywallTopic
    let onClose: () -> Void
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ProgressView()
            if isReady {
                SuperwallKit.PaywallView(
                    placement: placement,
                    onRequestDismiss: { _, _ in onClose() },
                    onSkippedView: { _ in Color.clear.onAppear(perform: onClose) },
                    onErrorView: { _ in failed }
                )
                .id(attempt)
                .ignoresSafeArea()
            }
        }
        .onAppear {
            // The headline follows {{ user.paywall_topic }}.
            Superwall.shared.setUserAttributes(["paywall_topic": topic.kind])
            isReady = true
        }
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PlansUnavailable { attempt += 1 }
            SecondaryButton(title: "Not now", action: onClose)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

private extension PaywallTopic {
    /// The kind only, never the name: "Back Relief" or "Better Sleep" would tell Superwall about the person's body.
    var kind: String {
        switch self {
        case .yourProgram: "your_program"
        case .program: "program"
        case .stretchClass: "class"
        case .everything: "everything"
        }
    }
}
```

This file is already in the app. Replace all of it.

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
@@ -41,19 +41,14 @@ protocol PurchaseService: AnyObject {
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
+        service.supportsDashboardPaywall && PaywallConfig.style == .superwall
     }
```

**Change `Sources/Config/PaywallConfig.swift`**

```diff
--- a/Sources/Config/PaywallConfig.swift
+++ b/Sources/Config/PaywallConfig.swift
@@ -26,6 +26,6 @@ struct Benefit: Identifiable {
 
 enum PaywallStyle {
-    /// The paywall designed in the RevenueCat dashboard (needs a key).
-    case revenueCat
+    /// The paywall designed in the Superwall dashboard (needs a key).
+    case superwall
     /// The paywall in `Features/Paywall` (works with or without a key).
     case custom
@@ -35,5 +35,5 @@ enum PaywallStyle {
 enum PaywallConfig {
     /// Without a key the custom paywall is always used.
-    static let style: PaywallStyle = .custom
+    static let style: PaywallStyle = .superwall
     /// `{program}` is the program picked from the onboarding answers, e.g. "Hip Mobility".
     static let headline = "Unlock your {program} program"
```

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -13,5 +13,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall(onClose: onClose)
+            DashboardPaywall(placement: "locked_content", topic: topic, onClose: onClose)
         } else {
             let hour = RoomHour(at: now)
```

The paywall of the onboarding is in the room of `OnboardingView.swift`, not in `PaywallView.swift`. The rest of this file changes in step 3.

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -5,4 +5,5 @@ import SwiftUI
 struct OnboardingView: View {
     @Environment(AppModel.self) private var model
+    @Environment(PurchaseStore.self) private var store
     @Environment(\.now) private var now
     @Environment(\.scenePhase) private var scenePhase
@@ -85,4 +86,10 @@ struct OnboardingView: View {
                 .ignoresSafeArea()
             }
+            .overlay {
+                if scene == .paywall, store.showsDashboardPaywall {
+                    DashboardPaywall(placement: "onboarding_plan", topic: paywallTopic) { model.paywallSeen = true }
+                        .transition(reduceMotion ? .opacity : .offset(y: full))
+                }
+            }
             .animation(reduceMotion ? Motion.step : Motion.arrive, value: scene)
         }
@@ -135,6 +149,9 @@ struct OnboardingView: View {
             PlanPanel { model.questionsDone = true }
         case .paywall:
-            PaywallPanel(topic: paywallTopic)
-                .frame(height: min(most, full * (typeSize.isAccessibilitySize ? 0.78 : full < 750 ? 0.72 : 0.68)))
+            Group {
+                // The Superwall page covers the room, so the paper under it stays empty.
+                if store.showsDashboardPaywall { Color.clear } else { PaywallPanel(topic: paywallTopic) }
+            }
+            .frame(height: min(most, full * (typeSize.isAccessibilitySize ? 0.78 : full < 750 ? 0.72 : 0.68)))
         case .start:
             StartPanel(chosenHour: $chosenHour, onDone: leave)
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. After "Your plan" your Superwall paywall comes up, and the X goes on to the reminder question. A locked class opens the same paywall.

## 3. Supabase: your database

Lithe keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `SettingsView.swift` | "Everything Lithe stores stays on this iPhone: classes, photos, milestones, favorites and your schedule." |
| `ProfileView.swift` | "Used only to estimate calories, on this iPhone. Leave it blank for a rough estimate." |
| `ProgressPhotosSection.swift` | "Take a photo in the same pose every few weeks to see how far you have come. They stay on this iPhone." |
| `ReportAchievementSheet.swift` | "Optional. Stored on this iPhone only." |
| `project.yml` (`NSCameraUsageDescription`) | "… uses the camera to take progress photos. They stay on this iPhone." |
| `project.yml` (`NSPhotoLibraryUsageDescription`) | "… lets you pick progress photos from your library. They stay on this iPhone." |

**The simplest way:** send no photos and no body details. Then only the first line has to change, and the five others stay true. The code below already leaves out the name, water, sex, birth date, weight and height.
The paywall makes no such promise. "Lithe reads nothing from Health." in Settings stays true.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The answers, the profile and the settings | `user_id` | `AppModel` | `OnboardingView.leave()`, and when an answer, a setting or the program changes (`ProfileView.swift`, `SettingsView.swift`, `AppModel.join()`) | with the user |
| `class_sessions` | A class that was finished, or ended early after at least one hold | `id` | `ClassSession` | `PlayerView.save()` | `RecentSessions.swift` |
| `scheduled_classes` | A class planned for a day and time | `id` | `ScheduledClass` | `ScheduleSheet.save()` | `ScheduledSection.remove()` |
| `favorite_classes` | A hearted class | `user_id,class_id` | `FavoriteClass` | `FavoriteButton.swift` | `FavoriteButton.swift`, when the heart is taken off |
| `reported_achievements` | A milestone the person reports | `id` | `ReportedAchievement` | `ReportAchievementSheet.submit()` | `ReportedAchievementView.swift` |
| `progress_photos` | A progress photo | `id` | `ProgressPhoto` | `ProgressPhotosSection.store()` | `PhotoViewer.swift` |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **Progress photos show a person's body.** Leave them on the phone if you can. If you do send them, they go to the private bucket `photos` with `Backend.uploadPhoto`. Save the path it returns in `photo_path`, for `ReportedAchievement.photoData` too. When a photo is deleted in the app, delete its file as well.
- **Many columns are about the body or health:** `goal`, `start_focus`, `flexibility`, `sleep`, `water`, `sex`, `birth_date`, `weight_kg` and `height_cm`. Only save what you need on a second phone, and name it in your privacy policy.
- `calories` is the app's own estimate. Nothing in these tables is read from Apple Health, and nothing read from it may go in later: Apple does not allow that data in advertising or analytics.
- Points, streaks, the mat, earned achievements and the progress in a program are worked out from the classes. They have no columns.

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

    /// Adds the row, or replaces the one with the same key. `key` is the table's primary key, for example "user_id,lesson_id".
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
///
/// The name, water, sex, birth date, weight and height of Profile are left out too. They stay on the phone until you add them.
nonisolated struct ProfileRow: Encodable, Sendable {
    let goal, start_focus, familiarity, flexibility, routine, exercise, sleep: String?
    let preferences: [String]
    let practice_level: Int
    let active_program_id: String?
    let uses_metric, tracks_calories: Bool
    let voice_level: String
    let voice_volume: Double
    let shows_class_tips, reminder_on: Bool
    let reminder_minutes: Int
    let health_on: Bool
    let appearance: String
    /// Only sent when the onboarding ends. Nil leaves the column as it is.
    let onboarding_done_at: Date?
}

extension AppModel {
    /// The answers and the settings. Save it when the onboarding ends, and again when an answer, a setting or the program changes.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        ProfileRow(
            goal: goal?.rawValue, start_focus: startFocus?.rawValue, familiarity: familiarity?.rawValue, flexibility: flexibility?.rawValue,
            routine: routine?.rawValue, exercise: exercise?.rawValue, sleep: sleep?.rawValue,
            preferences: preferences.map(\.rawValue).sorted(), practice_level: level.rawValue, active_program_id: activeProgramID,
            uses_metric: usesMetric, tracks_calories: tracksCalories, voice_level: voiceLevel.rawValue, voice_volume: voiceVolume,
            shows_class_tips: showsClassTips, reminder_on: reminderOn, reminder_minutes: reminderMinutes, health_on: healthOn,
            appearance: appearance.rawValue, onboarding_done_at: onboardingDoneAt
        )
    }
}

nonisolated struct ClassSessionRow: Encodable, Sendable {
    let id: UUID
    let class_id, title: String
    let started_at, ended_at: Date
    let seconds, points, calories: Int
    let program_id: String?
    let program_day: Int?
    let saved_to_health: Bool
}

extension ClassSession {
    var row: ClassSessionRow {
        ClassSessionRow(
            id: id, class_id: classID, title: title, started_at: startedAt, ended_at: endedAt,
            seconds: seconds, points: points, calories: calories,
            program_id: programID, program_day: programDay, saved_to_health: savedToHealth
        )
    }
}
```

These two rows are ready. Write the others in the same way, from the table above. The change to `OnboardingView.swift` saves `profiles` when the onboarding ends, and sends the events of the onboarding.

**Change `Sources/Features/Player/PlayerView.swift`**

```diff
--- a/Sources/Features/Player/PlayerView.swift
+++ b/Sources/Features/Player/PlayerView.swift
@@ -65,4 +65,6 @@ struct PlayerView: View {
         withAnimation(Motion.animation(Motion.light.delay(0.2), reduceMotion: reduceMotion)) { dusk = 1 }
         player.start()
+        // Never which class: names like "Gentle Back Relief" would say something about the person's body.
+        Analytics.track("class_started", ["free_class": launch.stretchClass.isFree, "in_program": launch.programID != nil])
     }
 
@@ -109,5 +111,10 @@ struct PlayerView: View {
         saved = session
         withAnimation(Motion.animation(Motion.light, reduceMotion: reduceMotion)) { dusk = 0 }
-        if model.healthOn { saveToHealth(session) }
+        if player.isFinished {
+            Analytics.track("class_completed", ["minutes": session.minutes, "in_program": launch.programID != nil])
+        } else {
+            Analytics.track("class_stopped", ["minutes": session.minutes, "in_program": launch.programID != nil])
+        }
+        if model.healthOn { saveToHealth(session) } else { send(session) }
     }
 
@@ -122,5 +129,11 @@ struct PlayerView: View {
             health = session.savedToHealth ? .saved : .failed
             try? context.save()
+            send(session)
         }
     }
+
+    private func send(_ session: ClassSession) {
+        let row = session.row
+        Task { try? await Backend.save(row, in: "class_sessions", key: "id") }
+    }
 }
```

This change also sends the class events of step 4.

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

`ClassSession`, `ScheduledClass`, `ReportedAchievement` and `ProgressPhoto` already have such an `id`. Use it.

**The delete button** is "Delete my data" in Settings. On the phone it keeps the answers and the settings, as before. On the server everything goes:

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -100,4 +107,11 @@ struct OnboardingView: View {
         }
         .onDisappear(perform: stopStretch)
+        .onAppear {
+            if stepNumber == 1 { Analytics.track("onboarding_started") }
+        }
+        .onChange(of: stepNumber, initial: true) { _, number in
+            guard let number else { return }
+            Analytics.track("onboarding_step_viewed", ["step": number, "step_id": model.stage == .setup ? "start" : String(describing: model.step)])
+        }
         .sensoryFeedback(.selection, trigger: art)
         .sensoryFeedback(.success, trigger: hasStretched) { _, new in new }
@@ -215,5 +232,27 @@ struct OnboardingView: View {
     // MARK: Steps
 
+    /// Nil on the paywall, which sends its own events.
+    private var stepNumber: Int? {
+        switch model.stage {
+        case .questions: (OnboardingStep.order.firstIndex(of: model.step) ?? 0) + 1
+        case .setup: OnboardingStep.order.count + 1
+        case .paywall, .app: nil
+        }
+    }
+
+    /// Nil on a page without a question. Everything about the body or health is only ever "given".
+    private var answerForAnalytics: String? {
+        switch model.step {
+        case .welcome, .firstStretch, .plan: nil
+        case .goal, .startFocus, .flexibility, .exercise, .sleep: "given"
+        case .familiarity, .routine, .preferences:
+            model.chosen(for: model.step).isEmpty ? "none" : model.chosen(for: model.step).sorted().joined(separator: ",")
+        }
+    }
+
     private func next() {
+        if let answer = answerForAnalytics {
+            Analytics.track("question_answered", ["step": stepNumber ?? 0, "question": String(describing: model.step), "answer": answer])
+        }
         stopStretch()
         if let next = model.step.next { model.step = next }
@@ -248,4 +287,8 @@ struct OnboardingView: View {
     /// The paper and Noa leave, the room stays, and Home comes in over it.
     private func leave() {
+        Analytics.track("question_answered", ["step": stepNumber ?? 0, "question": "reminder", "answer": model.reminderOn ? "on" : "off"])
+        Analytics.track("onboarding_completed")
+        let profile = model.profileRow(onboardingDoneAt: .now)
+        Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
         let changesLight = hour != RoomHour(at: .now)
         chosenHour = nil
```

**Change `Sources/Features/Settings/SettingsView.swift`**

```diff
--- a/Sources/Features/Settings/SettingsView.swift
+++ b/Sources/Features/Settings/SettingsView.swift
@@ -128,9 +128,5 @@ struct SettingsView: View {
             .noticeAlert($notice)
             .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
-                Button("Delete data", role: .destructive) {
-                    deleteData()
-                    notice = Notice(title: "Your data is deleted",
-                                    message: "Your history, your name and your body details are gone from this iPhone.")
-                }
+                Button("Delete data", role: .destructive) { deleteEverywhere() }
             } message: {
                 Text("Classes, points, progress photos, milestones, favorites, scheduled classes and your name, sex, birth date, weight and height are removed. Your level, your goal and the other answers you gave Noa, and your settings stay. Workouts already saved to Apple Health stay there.")
@@ -199,4 +195,19 @@ struct SettingsView: View {
     }
 
+    /// The server first: if that fails nothing is deleted, so a person never believes that the rows are gone.
+    private func deleteEverywhere() {
+        Task {
+            do {
+                try await Backend.deleteAccount()
+            } catch {
+                notice = Notice(title: "Nothing was deleted", message: "Check your connection and try again.")
+                return
+            }
+            deleteData()
+            notice = Notice(title: "Your data is deleted",
+                            message: "Your history, your name and your body details are gone from this iPhone, and everything on our server is deleted.")
+        }
+    }
+
     private func deleteData() {
         Reminders.cancelAll()
```

**Check:** finish the onboarding and one class. `profiles` and `class_sessions` each have a row. To test without waiting, turn on "Quick timers" in Settings: it is there in builds from Xcode. Then tap "Delete my data": both rows are gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

Everything happens in one room. The steps are in `OnboardingStep.order`, and "start" comes after the paywall. That makes 12, and each one sends `onboarding_step_viewed`.
Each question also sends `question_answered`. Going back sends the step again. Someone who closes the app goes on at the same step.

| Step | `step_id` | What it asks | Answers | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | The first words, no question | | |
| 2 | `goal` | What do you want most? | never sent, only `given` | `goal` |
| 3 | `startFocus` | Where should we start? | never sent, only `given` | `start_focus` |
| 4 | `familiarity` | Have you stretched before? | `never`, `recently`, `onAndOff`, `sixMonths`, `overYear` | `familiarity` |
| 5 | `flexibility` | How flexible do you feel? | never sent, only `given` | `flexibility` |
| 6 | `routine` | What is a normal day like? | `office`, `home`, `moving` | `routine` |
| 7 | `exercise` | How often do you exercise? | never sent, only `given` | `exercise` |
| 8 | `preferences` | What else do you like to do? | `gym`, `yoga`, `dance`, `running`, `weights`, `martialArts`, `gymnastics`, `skating`, `crossTraining`, `other` with commas, or `none` | `preferences` |
| 9 | `sleep` | How long do you sleep? | never sent, only `given` | `sleep` |
| 10 | `firstStretch` | A first stretch of 20 seconds, which can be skipped | | |
| 11 | `plan` | Your plan, no question. It also sets the level | | `practice_level` |
| | | The paywall | | |
| 12 | `start` | When do you like to stretch? | sent as question `reminder`: `on`, `off` | `reminder_on`, `reminder_minutes`, `active_program_id`, `onboarding_done_at` |

Someone who has Pro already does not see the paywall.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `LitheApp.swift` | |
| `onboarding_started` | Step 1 shows | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | An answer is picked, or the button under a question | `OnboardingView.next()` | `step`, `question`, `answer` |
| `question_answered` | The reminder question | `OnboardingView.leave()` | `step`, `question` = `reminder`, `answer` |
| `onboarding_completed` | The last step ends | `OnboardingView.leave()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `class_started` | The player opens | `PlayerView.start()` | `free_class`, `in_program` |
| `class_completed` | A class runs to its end. **The main action of this app** | `PlayerView.save()` | `minutes`, `in_program` |
| `class_stopped` | A class is ended early, after at least one hold | `PlayerView.save()` | `minutes`, `in_program` |
| `first_stretch_completed` | The stretch of step 10 runs to its end | `OnboardingView.swift`, where `hasStretched` becomes true | |
| `program_joined` | A program is started | `AppModel.join()` | `reminder` |
| `class_scheduled` | A class is planned | `ScheduleSheet.save()` | `reminder` |
| `favorite_added` | A heart is set | `FavoriteButton.swift` | |
| `milestone_reported` | A milestone is added | `ReportAchievementSheet.submit()` | none, on purpose |
| `progress_photo_added` | A photo is added | `ProgressPhotosSection.store()` | none, on purpose |

**Never send to Mixpanel:** the name, the goal, where the person wants to start, how flexible they are, how much they exercise, their sleep, water, sex, birth date, weight, height, calories, milestones, photos, or anything from Apple Health.
The events also do not say which class or program it was, because many of them are for a sore back or bad sleep. Which classes people like best is in Supabase: `class_sessions` has the `class_id`.
Superwall gets one word, because the paywall's headline needs it: `paywall_topic`, which is `your_program`, `program`, `class` or `everything`. Never send it a name of a program or a class.

### The code

`Analytics.swift` is in the app since step 2.

**Change `Sources/LitheApp.swift`**

```diff
--- a/Sources/LitheApp.swift
+++ b/Sources/LitheApp.swift
@@ -13,4 +13,8 @@ struct LitheApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [ClassSession.self, ProgressPhoto.self, ReportedAchievement.self,
```

The events of the onboarding are in the change to `OnboardingView.swift` in step 3, and those of a class in `PlayerView.swift` in step 3.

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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `class_completed`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, delete `PaywallPanel.swift`, `PlanRow.swift`, `TrialLine.swift` and `TrialMilestone.swift`. In `PaywallView.swift` keep only `DashboardPaywall`, and in `OnboardingView.swift` keep only the empty paper behind the Superwall page. Then delete the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. Keep `PlansUnavailable.swift`: `DashboardPaywall` shows it without a connection.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
