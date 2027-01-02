import Foundation

/// The words and plans of the paywall. Prices here are only what the practice purchase shows;
/// real prices come from the App Store through RevenueCat.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Breathe with your own concertina"
    /// What is inside, as plain facts that can be counted in the app.
    static let features = [
        PaywallFeature(symbol: "wind", title: "\(Catalog.exercises.count) breathing patterns",
                       text: "And \(Catalog.routines.count) sets that play a few of them one after another."),
        PaywallFeature(symbol: "waveform", title: "It sounds while you breathe",
                       text: "Close your eyes: the reeds tell you when to go in and out."),
        PaywallFeature(symbol: "music.note.list", title: "A book that plays your week",
                       text: "Each session punches a hole. Press play to hear them."),
        PaywallFeature(symbol: "iphone", title: "Works without internet",
                       text: "No account and no sign-in. Open it and breathe."),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 49.99, trialDays: 7),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 9.99),
    ]
    static let defaultPlan: PlanID = .yearly
}
