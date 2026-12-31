import Foundation

/// The pages of the paywall, in order. Without a plan that has a trial only `plans` is shown.
enum PaywallStep: Int, CaseIterable {
    case offer, reminder, timeline, plans

    var hasHero: Bool { self == .timeline || self == .plans }

    /// The photo at the top of the page and the look on its right half.
    var hero: (scene: String, after: EditRecipe) {
        self == .timeline
            ? ("scene-coast", EditRecipe(presetID: "honey200"))
            : ("scene-window", EditRecipe(presetID: "peach160", light: .leak, lightAmount: 0.45))
    }

    /// Every picture on this page, to make them before the page comes.
    var pictures: [SamplePicture] {
        switch self {
        case .offer: [PhoneMock.picture]
        case .reminder: []
        case .timeline, .plans: SplitHero.pictures(scene: hero.scene, after: hero.after)
        }
    }
}
