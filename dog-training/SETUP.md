# Make Goodpup yours: accounts, database, events and paywall

Goodpup runs as it is: Xcode builds it with no account, and its paywall is a **practice paywall** that never charges.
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
> `xcodebuild -scheme Goodpup -destination 'generic/platform=iOS Simulator' build`, and tell me what you could not test.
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
| 1 week | `pro_weekly` | subscription | 1 week | 3 days | $9.99 | `$rc_weekly` |
| 3 months | `pro_three_month` | subscription | 3 months | none | $29.99 | `$rc_three_month` |
| 6 months | `pro_six_month` | subscription | 6 months | none | $39.99 | `$rc_six_month` |
| 1 year | `pro_yearly` | subscription | 1 year | none | $59.99 | `$rc_annual` |

Put all four in one subscription group. The last column is the plan's name in `PaywallConfig.swift`, so you can see which is which.

**Check:** all four say *Ready to Submit*.

## 2. Superwall: the real paywall

Today the plans page is drawn by `PlansView.swift`, with the words and prices of `PaywallConfig.swift`. At the end of this step the page comes from your
Superwall account and looks the same. It stays a **soft** paywall: the X opens the app with the free lessons.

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
| `onboarding_complete` | After the onboarding, before the reminder page | `PaywallFlow.swift` |
| `locked_content` | A locked lesson, command, sound or article, and "See plans" in Settings | `PaywallSheet.swift`, from `AppModel.presentPaywall()` |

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
@@ -20,5 +20,8 @@ ACCENT_DARK = F08A5D
 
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
   Goodpup:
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
/// The paywall itself is `SuperwallPlans`; Superwall buys from inside it, so there are no plans to load here.
final class SuperwallPurchaseService: PurchaseService {
    private var onChange: (Bool) -> Void = { _ in }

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

**New file `Sources/Features/Paywall/SuperwallPlans.swift`**

```swift
import SuperwallKit
import SwiftUI

/// The paywall from the Superwall dashboard, in the place of `PlansView`. It closes from the X, after a purchase, and
/// when the dashboard decides to show no paywall. Without a connection it says so and offers another try.
/// Without a key Superwall is not there, and the practice page shows as before.
struct SuperwallPlans: View {
    let placement: String
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @State private var attempt = 0
    @State private var isReady = false

    var body: some View {
        if Superwall.isInitialized { dashboard } else { PlansView(onClose: onClose) }
    }

    private var dashboard: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ProgressView()
            if isReady {
                PaywallView(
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
            // The headline on the paywall reads {{ user.dog_name }}.
            Superwall.shared.setUserAttributes(["dog_name": model.dog.name])
            isReady = true
        }
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Plans couldn't load. Check your connection.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
            LinkButton(title: "Try again", color: Theme.accent) { attempt += 1 }
            LinkButton(title: "Not now", action: onClose)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
```

**Change `Sources/Purchases/PurchaseService.swift`**

```diff
--- a/Sources/Purchases/PurchaseService.swift
+++ b/Sources/Purchases/PurchaseService.swift
@@ -25,12 +25,7 @@ enum PurchaseServiceFactory {
     /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked, the mock otherwise.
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

**Change `Sources/Features/Paywall/PaywallFlow.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallFlow.swift
+++ b/Sources/Features/Paywall/PaywallFlow.swift
@@ -12,5 +12,5 @@ struct PaywallFlow: View {
             switch step ?? (model.entitled ? .reminders : .plans) {
             case .plans:
-                PlansView(onClose: showReminders)
+                SuperwallPlans(placement: "onboarding_complete", onClose: showReminders)
                     .transition(TimeSlide(forward: true))
             case .reminders:
```

**Change `Sources/Features/Paywall/PaywallSheet.swift`**

```diff
--- a/Sources/Features/Paywall/PaywallSheet.swift
+++ b/Sources/Features/Paywall/PaywallSheet.swift
@@ -18,5 +18,5 @@ private struct PaywallSheet: ViewModifier {
         content
             .sheet(item: $entry, onDismiss: { model.presentedPaywall = nil }) { _ in
-                PlansView { entry = nil }
+                SuperwallPlans(placement: "locked_content") { entry = nil }
             }
             .onChange(of: model.presentedPaywall) { _, next in
```

Delete `Sources/Purchases/RevenueCatPurchaseService.swift`. 

**Check:** the app builds, and after the onboarding your Superwall paywall shows, with the dog's name in the headline.

## 3. Supabase: your database

Goodpup keeps everything on the phone. With Supabase it also keeps a copy in your own database. The app stays usable without a connection.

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
| `project.yml` (`NSLocationWhenInUseUsageDescription`) | "… to draw the route and measure the distance. It stays on this iPhone." |

### The tables

One person is one user. Each row has a `user_id` that the database fills in.

| Table | What one row is | Key | From | Save it in | Remove it |
|---|---|---|---|---|---|
| `profiles` | The dog and the settings | `user_id` | `AppModel.answers` through `DogProfile`, and `AppModel` | `OnboardingView.next()`, and when the profile or a setting changes | with the user |
| `lesson_records` | A finished lesson | `user_id,lesson_id` | `LessonRecord` | `LessonReader.complete()` | with the user |
| `checklist_ticks` | A ticked line of a checklist | `user_id,lesson_id,item` | `ChecklistTick` | `ChecklistPage.swift` | when it is unticked |
| `mastered_commands` | A command the dog knows | `user_id,command_id` | `MasteredCommand` | `ModelContext.setMastered()` | when it is taken off |
| `training_sessions` | One timed practice | `id` | `TrainingSession` | `TrainerView.finish()` | with the user |
| `walks` | One walk | `id` | `Walk` | `WalkCard.save()`, `WalkEditor.save()` and `MainView.saveInterruptedWalk()` | when the walk is deleted |
| `care_events` | A calendar event | `id` (the app's `reminderID`) | `CareEvent` | `EventEditor.save()` | `EventEditor.delete()` |
| `health_checks` | One check-in a day | `user_id,day` | `HealthCheck` | `HealthCheckEditor.save()` | when it is emptied |
| `moments` | A photo with a caption | `id` | `Moment` | `MomentComposer.swift` | when the moment is deleted |

Every column, with its type and its allowed values, is in [`setup/supabase.sql`](setup/supabase.sql).

- **Walk routes show where a person lives.** The simplest way: send walks without the route (leave `route` out, it stays empty). Then the promise above stays true.
- **Photos** (`Moment.photo` and the dog's picture) go to the private bucket `photos` with `Backend.uploadPhoto`. Save the path it returns in `photo_path` or `avatar_path`.
- `HealthCheck.symptoms` is one text with commas in the app and a list in the table: split it at the commas.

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
    let dog_name: String
    let gender, age, breed, daily_time, role: String
    let from_shelter: Bool
    let birthday: String?
    let known_commands, issues, favorites, seen_stamps: [String]
    let onboarding_done_at: Date?
    let uses_kilometres: Bool
    let passport_issued_at: Date?
    let reminder_on: Bool
    let reminder_time: String
    let reminder_weekdays: [Int]
}

extension AppModel {
    /// The dog and the settings. Save it when the onboarding ends, and again when the profile or a setting changes.
    /// Only the end of the onboarding gives a date: without one the column is left out, and the first date stays.
    func profileRow(onboardingDoneAt: Date? = nil) -> ProfileRow {
        let dog = dog
        return ProfileRow(
            dog_name: dog.name, gender: dog.gender, age: dog.age, breed: dog.breed, daily_time: dog.dailyTime, role: dog.role,
            from_shelter: dog.fromShelter, birthday: answer(DogProfile.Key.birthday),
            known_commands: dog.knownCommands.sorted(), issues: dog.issues.sorted(), favorites: favorites.sorted(), seen_stamps: seenStamps.sorted(),
            onboarding_done_at: onboardingDoneAt, uses_kilometres: usesKilometres, passport_issued_at: passportIssued,
            reminder_on: reminder.isOn, reminder_time: "\(reminder.hour):\(reminder.minute)", reminder_weekdays: reminder.weekdays.sorted()
        )
    }
}

nonisolated struct LessonRecordRow: Encodable, Sendable {
    let lesson_id: String
    let completed_at: Date
    let rating: Int?
}

extension LessonRecord {
    var row: LessonRecordRow { LessonRecordRow(lesson_id: lessonID, completed_at: completedAt, rating: rating) }
}
```

These two rows are ready. Write the others in the same way, from the table above.

**Change `Sources/Features/Lesson/LessonReader.swift`**

```diff
--- a/Sources/Features/Lesson/LessonReader.swift
+++ b/Sources/Features/Lesson/LessonReader.swift
@@ -149,12 +149,18 @@ struct LessonReader: View {
 
     private func complete() {
+        let record: LessonRecord
         if let existing = records.first(where: { $0.lessonID == lesson.id }) {
             existing.rating = rating ?? existing.rating
+            record = existing
         } else {
-            context.insert(LessonRecord(lessonID: lesson.id, rating: rating))
+            record = LessonRecord(lessonID: lesson.id, rating: rating)
+            context.insert(record)
             let done = Set(records.map(\.lessonID)).union([lesson.id])
             finishesCourse = course.lessons.allSatisfy { done.contains($0.id) }
         }
         try? context.save()
+        Analytics.track("lesson_completed", ["lesson_id": lesson.id, "course_id": course.id, "rating": rating ?? 0])
+        let row = record.row
+        Task { try? await Backend.save(row, in: "lesson_records", key: "user_id,lesson_id") }
         celebrations += 1
         go(.lessonDone)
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

In this app that button is "Delete all data" in Settings (`DataReset.deleteAll`, called from `SettingsView.swift`).

**Check:** finish the onboarding and one lesson. `profiles` and `lesson_records` each have a row.

## 4. Mixpanel: your events

More about the method: [Plan and check Mixpanel events](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-numbers/references/skill-mixpanel-events.md).

1. Make a project at [mixpanel.com](https://mixpanel.com). Choose where the data is kept (US, EU or India): it cannot be changed later. For the EU or India, add the server address in `Analytics.swift`.
2. In **Project settings** copy the **project token** into `Config/Secrets.xcconfig` (see [Your keys](#your-keys)).
3. Add the code below. Then add the events of the table one at a time, and look at each one in Mixpanel before the next.

### The onboarding, step by step

There are 14 steps in `OnboardingConfig.steps`. Each one sends `onboarding_step_viewed`. Each question also sends `question_answered`.

| Step | `step_id` | What it asks | Answers | Saved in `profiles` as |
|---|---|---|---|---|
| 1 | `welcome` | Start page, with Restore | | |
| 2 | `gender` | Your dog is | `girl`, `boy` | `gender` |
| 3 | `age` | Your dog's age | `puppy`, `young`, `adolescent`, `adult`, `senior` | `age` |
| 4 | `breed` | What breed is your dog? | a breed of the list; typed by hand is sent as `other` | `breed` |
| 5 | `name` | What's your dog's name? | never sent, only `given` | `dog_name` |
| 6 | `shelter` | Adopted from a shelter? | `yes`, `no` | `from_shelter` |
| 7 | `goodCompany` | A page, no question | | |
| 8 | `commandsBasic` | Which commands does the dog know? | command ids with commas, or `none` | `known_commands` |
| 9 | `commandsMore` | What about these? | command ids with commas, or `none` | `known_commands` |
| 10 | `progress` | A page, no question | | |
| 11 | `issues` | Which behaviour would you like to work on? | `barking`, `pulling`, `alone`, `potty`, `chewing`, `nipping`, `jumping`, `recall`, or `none` | `issues` |
| 12 | `dailyTime` | How much time a day? | `tiny`, `short`, `medium`, `long` | `daily_time` |
| 13 | `almostReady` | A page, no question | | |
| 14 | `loader` | Makes the plan; half way it asks the dog's role | `friend`, `kid`, `family`, `guard` | `role` |

After step 14 come the paywall and then the reminder page.

### All events

| Event | When | Where in the code | Properties |
|---|---|---|---|
| `app_opened` | The app starts | `GoodpupApp.swift` | |
| `onboarding_started` | Step 1 shows for the first time | `OnboardingView.swift` | |
| `onboarding_step_viewed` | A step shows | `OnboardingView.swift` | `step`, `step_id` |
| `question_answered` | The button under a question | `OnboardingView.next()` | `step`, `question`, `answer` |
| `question_answered` | The dog's role is picked | `LoaderStep.swift` | `question` = `role`, `answer` |
| `onboarding_completed` | The last step ends | `OnboardingView.next()` | |
| `paywall_viewed` | The paywall opens | `SuperwallPurchaseService.swift` | `placement`, `paywall_name` |
| `paywall_dismissed` | Closed without buying | `SuperwallPurchaseService.swift` | `placement` |
| `trial_started` | A free trial starts | `SuperwallPurchaseService.swift` | `plan` |
| `purchase_completed` | A paid plan starts | `SuperwallPurchaseService.swift` | `plan` |
| `restore_completed` | Restore worked | `SuperwallPurchaseService.swift` | |
| `reminder_set` | "Get reminders" on the page after the paywall | `ReminderSetupView.turnOn()` | `on`, `days` |
| `lesson_completed` | A lesson ends. **The main action of this app** | `LessonReader.complete()` | `lesson_id`, `course_id`, `rating` |
| `training_finished` | A practice ends | `TrainerView.finish()` | `command_id`, `seconds`, `successes`, `attempts` |
| `command_mastered` | A command is marked as known | `ModelContext.setMastered()` | `command_id` |
| `pledges_taken` | The five pledges are done, the passport opens | `CommitmentView.next()` | |
| `walk_saved` | A walk is saved | `WalkCard.save()`, `WalkEditor.save()` | `minutes`, `live` |
| `event_added` | A new calendar event | `EventEditor.save()` | `kind`, `repeats` |
| `health_check_saved` | The daily check is saved | `HealthCheckEditor.save()` | none, on purpose |
| `moment_added` | A photo is added | `MomentComposer.swift` | |
| `sound_played` | A calming sound starts | `SoundPlayer.play()` | `sound_id` |

**Never send to Mixpanel:** the dog's name, a typed breed, notes, captions, symptoms, or anything about the place of a walk. Superwall does get the dog's name, because the paywall's headline shows it.

### The code

`Analytics.swift` is there since step 2. Now add the events.

**Change `Sources/GoodpupApp.swift`**

```diff
--- a/Sources/GoodpupApp.swift
+++ b/Sources/GoodpupApp.swift
@@ -21,4 +21,8 @@ struct GoodpupApp: App {
                     await store.start(model: model)
                 }
+                .task {
+                    Analytics.track("app_opened")
+                    if let user = try? await Backend.userID() { Analytics.identify(user) }
+                }
         }
         .modelContainer(for: [
```

**Change `Sources/Features/Onboarding/OnboardingView.swift`**

```diff
--- a/Sources/Features/Onboarding/OnboardingView.swift
+++ b/Sources/Features/Onboarding/OnboardingView.swift
@@ -55,5 +55,11 @@ struct OnboardingView: View {
         .background(Theme.background.ignoresSafeArea())
         .sensoryFeedback(.impact(weight: .light), trigger: advances)
-        .onAppear { hasEntered = true }
+        .onAppear {
+            if !hasEntered { Analytics.track("onboarding_started") }
+            hasEntered = true
+        }
+        .onChange(of: index, initial: true) { _, now in
+            Analytics.track("onboarding_step_viewed", ["step": now + 1, "step_id": steps[now].id])
+        }
     }
 
@@ -80,6 +86,12 @@ struct OnboardingView: View {
     private func next() {
         guard gate.opens() else { return }
+        if step.isQuestion {
+            Analytics.track("question_answered", ["step": index + 1, "question": step.id, "answer": answerForAnalytics])
+        }
         guard index < steps.count - 1 else {
+            Analytics.track("onboarding_completed")
             model.onboardingDone = true
+            let profile = model.profileRow(onboardingDoneAt: .now)
+            Task { try? await Backend.save(profile, in: "profiles", key: "user_id") }
             return
         }
@@ -88,4 +100,14 @@ struct OnboardingView: View {
     }
 
+    /// Option ids only. The dog's name is never sent, and a breed that was typed by hand is sent as "other".
+    private var answerForAnalytics: String {
+        let answer = model.answer(step.id) ?? ""
+        return switch step.kind {
+        case .name: "given"
+        case .breed: OnboardingConfig.breeds.contains(answer) ? answer : "other"
+        default: answer
+        }
+    }
+
     private func back() {
         guard index > 0 else { return }
```

**Change `Sources/Features/Onboarding/LoaderStep.swift`**

```diff
--- a/Sources/Features/Onboarding/LoaderStep.swift
+++ b/Sources/Features/Onboarding/LoaderStep.swift
@@ -29,4 +29,5 @@ struct LoaderStep: View {
             RoleSheet { role in
                 model.setAnswer(role, for: DogProfile.Key.role)
+                Analytics.track("question_answered", ["question": DogProfile.Key.role, "answer": role])
                 Task {
                     // Lets the picked row show its check before the card closes.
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
`trial_started` → `purchase_completed` within 7 days; and how many people come back for `lesson_completed`. Leave out everything with `debug`.

## 5. Last check

On your iPhone, with a build from Xcode or TestFlight and a [sandbox tester](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-money/references/skill-superwall-paywall.md):

- [ ] The paywall looks like the pictures in `setup/paywall/`, in light and in dark, and shows your real prices.
- [ ] Buying opens the locked parts. Cancelling the purchase changes nothing.
- [ ] Delete the app, install it again, tap Restore: the locked parts are open again.
- [ ] In airplane mode the app says that the plans could not load, and it does not get stuck.
- [ ] One full onboarding shows every `onboarding_step_viewed` in Mixpanel, in order, with `debug`.
- [ ] Your rows are in Supabase. A second phone does not see them.
- [ ] "Delete" in the app removes the user and the rows in Supabase.

**Then take the practice paywall out.** When all of this works, let `SuperwallPlans` show its `dashboard` every time. Then delete `PlansView.swift`, `PlanTile.swift` and `PaywallLinks.swift`, and the parts of `PurchaseService`, `PurchaseStore`, `MockPurchaseService` and `PaywallConfig` that only they used. The thank-you page in `PlansView` goes with them: if you want to keep it, move it to its own view and show it from `SuperwallPlans` after a purchase. From then on the app needs the Superwall key: without it, it stops when the paywall opens.

After that, go on with [release to the App Store](https://github.com/Benji-App-Studio/benji-app-skills/blob/main/skills/benji-launch/references/skill-asc-release.md).
