import Foundation

/// Names of the bundled illustrations (all made for this template, see the README). Replace the files in
/// `Resources/Assets.xcassets` and keep the names.
enum Art {
    static let miraFront = "mira-front"
    static let miraHug = "mira-hug"
    static let miraWelcome = "mira-welcome"
    static let miraGuaSha = "mira-guasha"
    static let miraSkincare = "mira-skincare"
    static let highFive = "art-highfive"
    static let plan = "art-plan"
    static let guaShaTools = "art-guasha-tools"
    static let reachProfile = "reach-profile"
    static let scenePark = "scene-park"
    static let sceneHome = "scene-home"
    static let sceneRun = "scene-run"
    static let tipMoisturizer = "tip-moisturizer"
    static let tipSleep = "tip-sleep"

    enum Exercise {
        static let palmGlide = "ex-palm-glide"
        static let browLift = "ex-brow-lift"
        static let foreheadSweep = "ex-forehead-sweep"
        static let eyeFrame = "ex-eye-v"
        static let featherTap = "ex-under-eye-tap"
        static let bridgeSlide = "ex-nose-slide"
        static let cheekBalloon = "ex-cheek-puff"
        static let appleLift = "ex-cheek-lift"
        static let smilePress = "ex-smile-press"
        static let kissHold = "ex-lip-pucker"
        static let jawSweep = "ex-jaw-sweep"
        static let skyKiss = "ex-sky-kiss"
        static let neckStretch = "ex-neck-stretch"
        static let templeCircles = "ex-temple-circles"
    }

    enum Recipe {
        static let oats = "recipe-oats"
        static let smoothie = "recipe-smoothie"
        static let salad = "recipe-salad"
    }

    /// Before and after halves of the three sample portraits.
    static func before(_ pair: Int) -> String { "pair-\(pair)-before" }
    static func after(_ pair: Int) -> String { "pair-\(pair)-after" }

    /// Avatars offered under Me › Profile.
    static let avatars = [miraFront, Exercise.cheekBalloon, Exercise.kissHold, Exercise.templeCircles, miraSkincare, miraHug]
}
