# Make Grainbox yours: accounts, database, events and paywall

Grainbox runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Grainbox -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| Weekly | `pro_weekly` | subscription | 1 week | 3 days | $6.99 | `$rc_weekly` |
| Yearly | `pro_yearly` | subscription | 1 year | none | $39.99 | `$rc_annual` |

Put both in one subscription group. The free trial is on the **weekly** plan: on the paywall, the switch "3-day free trial" means weekly when it is on, and yearly when it is off.
The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** both say *Ready to Submit*, and the weekly one shows its introductory offer.

## 2. Superwall: the real paywall

Today `TrialPaywall.swift` draws the paywall, with the words and prices of `PaywallConfig.swift`. At the end of this step it comes from your Superwall account and looks the same.
It is a **soft** paywall with four pages after the onboarding: the offer, a reminder, how the trial works, and the plans with an X. From a locked film or tool, only the plans open.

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

The prompt makes **two** paywalls: "Grainbox offer" with the four pages, and "Grainbox plans" with the last page alone. Publish both.

5. Make two campaigns, one for each placement below. Each gets its own paywall, for everyone without the `pro` entitlement, at 100%.

| Placement | Campaign and paywall | When it shows | In the code |
|---|---|---|---|
| `onboarding_complete` | "After onboarding": Grainbox offer | After the onboarding, as a full page, until it is closed once | `PaywallView.swift`, from `RootView.swift` |
| `locked_content` | "Locked": Grainbox plans | Saving with a Pro look, the Instant camera's shutter, "Save mix", a Pro film in a collage, pasting a Pro look, the card on Mixes, and "See Pro" in Settings, as a sheet | `PaywallView.swift`, from `MainView.swift`, `EditorView.swift` and `CollageEditorView.swift` |

What is free and what is Pro does not change, and there is no daily limit:

- **Free:** four films (Honey 200, Tidewater 400, Ash 400, Pocket Flash), every adjustment, the instant and white borders, every crop, collages, and the lab mixes without a Pro part.
- **Pro:** the other eight films, light leaks, flares, dust and scratches, the film strip border, the Instant camera, and saving your own mixes.

A person can try a Pro look in the editor; the paywall comes at Save. After a purchase the paywall closes by itself, because `RootView`, `MainView`, `EditorView` and `CollageEditorView` listen to `AppModel.entitled`.

**The reminder on page 2 stays a promise of the app.** Superwall asks for notifications. When the trial starts, `SuperwallPurchaseService` plans the notification of `TrialReminder.swift` for the day before the end.
Do not also switch on a trial notification in Superwall, or people get two.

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
@@ -20,5 +20,8 @@ ACCENT_DARK = FF7A52
 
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
   Grainbox:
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
import UserNotifications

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
            scheduleReminder(trialDays: product.trialPeriodDays)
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

    /// The reminder that "Remind me" on the paywall promised. The app asks for notifications for nothing else, so
    /// "allowed" means that the person wants it.
    private func scheduleReminder(trialDays: Int) {
        Task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            guard settings.authorizationStatus == .authorized else { return }
            await TrialReminder.schedule(trialDays: trialDays, appName: AppConfig.name)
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

    @State private var attempt = 0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ProgressView()
            // The app has a `PaywallView` of its own, so this one is called by its full name.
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

    private var failed: some View {
        VStack(spacing: Theme.Spacing.md) {
            PlansUnavailable { attempt += 1 }
            Button("Not now", action: onClose)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.tap)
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

**Change `Sources/Features/Paywall/PaywallView.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallView.swift
+++ b/Sources/Features/Paywall/PaywallView.swift
@@ -3,6 +3,5 @@ import SwiftUI
 /// The soft paywall. After onboarding it runs four steps (offer, trial reminder,
 /// how the trial works, plans); from a locked film or tool it opens straight on the plans.
-/// Either way it can be closed. With a RevenueCat key and `PaywallConfig.style == .revenueCat`,
-/// the dashboard paywall is shown instead.
+/// Either way it can be closed. With a Superwall key the paywall from the dashboard is shown instead.
 struct PaywallView: View {
     var fullChain = false
@@ -13,8 +12,5 @@ struct PaywallView: View {
     var body: some View {
         if store.showsDashboardPaywall {
-            DashboardPaywall()
-                .overlay(alignment: .topLeading) {
-                    GlyphButton(title: "Close", symbol: "xmark", tint: Theme.secondary, action: onClose)
-                }
+            DashboardPaywall(placement: fullChain ? "onboarding_complete" : "locked_content", onClose: onClose)
         } else {
             TrialPaywall(startStep: fullChain ? .offer : .plans, onClose: onClose)
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`.

**Check:** the app builds. Finish the onboarding: the four pages come, and the X on the last one opens the app. Choose a Pro film in the editor and tap Save: the plans open alone, in a sheet.
Buy the weekly plan with a sandbox tester after "Remind me": the notification comes one day before the end. In the sandbox a trial runs faster than in real life, so the notification still waits two real days.

## 3. Supabase: your database

Grainbox keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

**In your Supabase account**

1. Make a project at [supabase.com](https://supabase.com). Choose the region near your users: it cannot be changed later.
2. Open **SQL Editor › New query**, paste the whole of [`setup/supabase.sql`](setup/supabase.sql), and press **Run**. It makes the tables below, with their columns,
   and the rules that let each person see only their own rows. It is safe to run again.
3. Open **Authentication › Sign In / Providers** and turn on **Allow anonymous sign-ins** ([why, and its limits](https://supabase.com/docs/guides/auth/auth-anonymous)).
   The app then makes a user without asking for anything.
4. From **Project Settings › API Keys** copy the **publishable** key, and the project's address. Paste both into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).

**Check:** in **Table Editor** every table below is there and none shows *Unrestricted*.

### Where the photos live

**Leave the photos on the phone.** The app is complete that way, and it is the safest and the cheapest. What belongs in the cloud are the small things that a person cannot make again: the saved looks, the loved films and the settings.

What photos would cost, before you decide:

- The app keeps three files for each photo: the print and the original, both 3000 pixels long, and a small one for the roll. In our test one print had 1.4 to 2.4 MB, and the original about the same. So count with 3 to 5 MB for each photo.
- Supabase gives 1 GB of storage on the Free plan. That is 200 to 350 photos, of **all** your users together.
- The Pro plan has 100 GB, then [$0.0213 for each GB a month](https://supabase.com/docs/guides/storage/pricing). 1,000 people with 200 photos each are about 800 GB: around $15 a month more, and the downloads are counted apart.
- Photos show faces, homes and children. You then keep them, and must protect and delete them.

If you want a backup, make it a choice in Settings that is off at first. Send only the finished print (`RollFiles.full`), not the original and not the small one: that is half the size. Then:

1. After `Darkroom.develop()`, `Darkroom.redevelop()` or `Darkroom.fileCollage()`, upload the file with `Backend.uploadPhoto`, named with the print's `id` in small letters.
2. Then save the row in `roll_items` with the path that came back.
3. In `Darkroom.delete()`, remove the file and the row too.

On a new phone such a print can be looked at, but not edited again from the start, because the original stayed behind.

### Promises to change first

The app tells people that their data stays on the phone. From the first row you send, that is not true any more. Change these words **in the same version** that connects Supabase,
together with your privacy policy and App Store Connect › App Privacy. Or leave that data out of Supabase, and keep the promise.

| File | What it says now | Change it |
|---|---|---|
| `OnboardingConfig.swift` | "Real film looks in a few taps. Everything stays on your phone." | with the first row. For example: "Real film looks in a few taps. Your photos stay on your phone." |
| `SettingsView.swift` | "Everything stays on this phone. Deleting never touches photos you saved to Photos." | with the first row. For example: "Your photos stay on this phone. Deleting never touches photos you saved to Photos." |
| `CameraView.swift` | "Photos stay on this phone." | only when you send photos |
| `project.yml` | The camera question of the iPhone: "… Photos stay on this phone." | only when you send photos. Then run `xcodegen generate` |

The paywall makes no such promise.

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The settings of one person | `user_id` | `AppModel` | `OnboardingView.advance()` at the last step, then when `AppModel.toggleFavorite()` runs, a camera is picked in `CameraView.swift`, or the theme changes in `SettingsView.swift` | with the user |
| `mixes` | A look that the person saved with a name | `id` | `Mix` | `EditorView.saveMix()` | `MixesView.delete()` |
| `roll_items` | A print or a collage, **only with its picture** | `id` | `RollItem` | after `Darkroom.develop()`, `Darkroom.redevelop()` and `Darkroom.fileCollage()`, and the heart in `PrintDetailView.swift` | `Darkroom.delete()` |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql). Both models already have an `id` that never changes, so they need no `remoteID`.

- `recipe` holds the whole look in one value, as the app writes it (`EditRecipe`). When you add a part to `EditRecipe`, the table does not change.
- A mix has a name that a person typed. Do not use it for anything else.
- Use `roll_items` and the bucket `photos` only for the backup above. Without it they stay empty, and that is fine.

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
nonisolated struct ProfileRow: Encodable, Sendable {
    /// Nil is not sent, so a later save of the settings keeps the first date.
    let onboarding_done_at: Date?
    let favorite_films: [String]
    let camera_body, appearance: String
}

extension AppModel {
    /// The settings. Save it when the onboarding ends, and again when one of them changes.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        ProfileRow(onboarding_done_at: onboardingDoneAt, favorite_films: favoriteFilms, camera_body: cameraBody, appearance: appearance.rawValue)
    }
}

nonisolated struct MixRow: Encodable, Sendable {
    let id: UUID
    let name: String
    let recipe: EditRecipe
    let created_at: Date
}

extension Mix {
    var row: MixRow { MixRow(id: id, name: name, recipe: recipe, created_at: createdAt) }
}
```

These two rows are ready. Write `roll_items` in the same way if you make the backup.

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -131,4 +135,7 @@ struct OnboardingView: View {
         } else {
             model.onboardingDone = true
+            Analytics.track("onboarding_completed")
+            let profile = model.profileRow(onboardingDoneAt: .now)
+            Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
         }
     }
```

**Change `Sources/Features/Editor/EditorView.swift`**

```diff
--- a/Sources/Features/Editor/EditorView.swift
+++ b/Sources/Features/Editor/EditorView.swift
@@ -186,4 +186,7 @@ struct EditorView: View {
             mixCount += 1
             toast = Toast(text: "Mix saved: \(name)")
+            Analytics.track("mix_saved", ["film": mix.recipe.presetID])
+            let row = mix.row
+            Task { try? await Backend.save(row, in: "mixes", key: "id") }
         } catch {
             context.delete(mix)
```

**Change `Sources/Features/Mixes/MixesView.swift`**

```diff
--- a/Sources/Features/Mixes/MixesView.swift
+++ b/Sources/Features/Mixes/MixesView.swift
@@ -77,4 +77,6 @@ struct MixesView: View {
 
     private func delete(_ mix: Mix) {
+        let id = mix.id.uuidString
+        Task { try? await Backend.delete(from: "mixes", matching: ["id": id]) }
         withAnimation(Motion.reduced(Motion.step, reduceMotion: reduceMotion)) {
             context.delete(mix)
```

The lines with `Analytics` are events of step 4.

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

In this app that button is "Delete my data" in Settings (`SettingsView.deleteAll`, which calls `DataEraser.eraseAll()`). Call `Backend.deleteAccount()` there too.
The button is grey while there are no prints, mixes or loved films. A person without them still has a user in Supabase, so take out its line `.disabled(items.isEmpty && …)`.

**Check:** finish the onboarding: `profiles` has one row. Save a mix with Pro on: `mixes` has a row, and `recipe` shows its film. Delete the mix: the row is gone.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 7 steps in `OnboardingStep`. They ask **no questions**, so this app has no `question_answered` and no answers in `profiles`. Each step sends `onboarding_step_viewed`.

| Step | `step_id` | What it says | What the person does | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `simple` | Photo editing, kept simple | Continue | |
| 2 | `films` | A film for every mood | Continue | |
| 3 | `cameras` | Shoot, develop, done | Continue | |
| 4 | `collage` | Collages in a minute | Continue | |
| 5 | `tryFilm` | That golden-hour film look | "Try Honey 200", then Continue | |
| 6 | `tryFrame` | Give it an instant border | "Try the instant border", then Continue | |
| 7 | `tryPocket` | The throwaway camera feel | "Try Pocket Flash", then "Get started" | `onboarding_done_at` |

On steps 5 to 7 nobody can go on without the try, so the next step already tells you that they did it. Going back sends the step again; Mixpanel's funnel counts each person once.

After step 7 the four pages of the paywall come. Superwall counts its pages itself; in Mixpanel the paywall is one `paywall_viewed`.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `GrainboxApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `onboarding_completed` | "Get started" | `OnboardingView.advance()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | The free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `print_made` | A new photo is developed into the roll. **The main action of this app** | `CameraView.shoot()` and `EditorView.save()` | `from` (`camera`, `editor`), `film` |
| `collage_made` | A collage is saved to the roll | `CollageEditorView.save()` | `layout` |
| `mix_saved` | A look is saved with a name | `EditorView.saveMix()` | `film` |
| `photos_exported` | Prints are saved to Photos | `RollView.saveSelection()` and `PrintDetailView.save()` | `count` |
| `film_loved` | A heart is set on a film, not taken off | `AppModel.toggleFavorite()` | `film` |
| `tab_opened` | A tab is chosen | `TabStrip.swift` | `tab` |
| `data_deleted` | "Delete everything" | `SettingsView.deleteAll()` | |

`film` is the id from `FilmCatalog.swift`, such as `honey200`. It tells you which films people use, and so which ones could be free.

**Never send** to Mixpanel: a photo or a part of one, the caption of a collage, the name of a mix, or when and where a photo was taken.

**What Superwall gets:** no user attribute. No word on the paywall is about the person, so `DashboardPaywall.swift` sets none.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/GrainboxApp.swift`**

```diff
--- a/Sources/GrainboxApp.swift
+++ b/Sources/GrainboxApp.swift
@@ -15,4 +15,8 @@ struct GrainboxApp: App {
                 .environment(store)
                 .task { await store.start(model: model) }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [RollItem.self, Mix.self])
```

**Change `Sources/Config/OnboardingConfig.swift`**

```diff
--- a/Sources/Config/OnboardingConfig.swift
+++ b/Sources/Config/OnboardingConfig.swift
@@ -9,4 +9,7 @@ enum OnboardingStep: Int, CaseIterable, Identifiable {
     var id: Int { rawValue }
 
+    /// The step's name in Mixpanel. Keep it when you change the words of a step.
+    var eventID: String { String(describing: self) }
+
     var title: String {
         switch self {
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -36,4 +36,8 @@ struct OnboardingView: View {
         .environment(\.turnsPage, turnsPage)
         .task(id: step) { await SamplePicture.prepare(step.pictures + nextPictures) }
+        .onAppear { Analytics.track("onboarding_started") }
+        .onChange(of: step, initial: true) {
+            Analytics.track("onboarding_step_viewed", ["step": step.rawValue + 1, "step_id": step.eventID])
+        }
         .sensoryFeedback(.selection, trigger: step)
         .sensoryFeedback(.success, trigger: tried.count)
```

**Change `Sources/Features/Camera/CameraView.swift`**

```diff
--- a/Sources/Features/Camera/CameraView.swift
+++ b/Sources/Features/Camera/CameraView.swift
@@ -238,4 +238,5 @@ struct CameraView: View {
                 let recipe = camera.recipe
                 let item = try await Darkroom.develop(source, recipe: recipe, in: context)
+                Analytics.track("print_made", ["from": "camera", "film": recipe.presetID])
                 if let image = await ImageFiles.load(RollFiles.thumbnail(item.id)) {
                     ejected = EjectedPrint(id: item.id, image: image, hasBorder: recipe.frame != .none)
```

**Change `Sources/Features/Editor/EditorView.swift`**

```diff
--- a/Sources/Features/Editor/EditorView.swift
+++ b/Sources/Features/Editor/EditorView.swift
@@ -209,4 +212,5 @@ struct EditorView: View {
                     let item = try await Darkroom.develop(request.source, recipe: recipe, in: context)
                     studio.newPrints.insert(item.id)
+                    Analytics.track("print_made", ["from": "editor", "film": recipe.presetID])
                 }
                 savedCount += 1
```

**Change `Sources/Features/Collage/CollageEditorView.swift`**

```diff
--- a/Sources/Features/Collage/CollageEditorView.swift
+++ b/Sources/Features/Collage/CollageEditorView.swift
@@ -263,4 +263,5 @@ struct CollageEditorView: View {
                 let item = try await Darkroom.fileCollage(jpeg, in: context)
                 studio.newPrints.insert(item.id)
+                Analytics.track("collage_made", ["layout": layout.rawValue])
                 savedCount += 1
                 studio.showToast("Collage saved to your roll")
```

The events `onboarding_completed` and `mix_saved` are in the changes of step 3.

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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `print_made`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `PaywallView.swift` show only `DashboardPaywall`, and delete `TrialPaywall.swift`, `PaywallStep.swift`, `PaywallStyle.swift`, `CenteredTitle.swift`, `NoPaymentLine.swift`, `PageDots.swift`, `PhoneMock.swift`, `PlanPicker.swift`, `ReminderBell.swift`, `SplitHero.swift` and `TrialTimeline.swift`, with the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. In `OnboardingView.swift`, `nextPictures` then ends with `?? []`. Keep `PlansUnavailable.swift` (the new paywall shows it without a connection) and `TrialReminder.swift`.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
