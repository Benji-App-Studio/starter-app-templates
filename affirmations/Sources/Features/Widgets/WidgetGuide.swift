import SwiftUI

/// The words for one widget page: where it goes and how to add it. Used by the tour after the
/// paywall and by "Home Screen widgets" in Profile.
struct WidgetGuide: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let steps: [String]

    static let lockScreen = WidgetGuide(
        id: "lock",
        title: "Affirmations without unlocking your phone",
        subtitle: "Add a \(AppConfig.name) widget to your Lock Screen",
        steps: [
            "Touch and hold your Lock Screen, then tap Customize",
            "Choose Lock Screen and tap the widget row",
            "Find \(AppConfig.name) and tap the widget you want",
        ]
    )

    static let homeScreen = WidgetGuide(
        id: "home",
        title: "Add a widget to your Home Screen",
        subtitle: "Touch and hold an empty spot on your Home Screen, then tap Edit",
        steps: [
            "Touch and hold an empty spot on your Home Screen",
            "Tap Edit, then Add Widget",
            "Search for \(AppConfig.name), pick a size and tap Add Widget",
        ]
    )
}
