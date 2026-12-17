import Foundation

/// Onboarding copy, in the reference's order: four feature slides, the instrument question, then
/// microphone access. The reference's fourth slide sold AI chord detection; this one offers the
/// offline chord library instead.
enum OnboardingConfig {
    static let slides: [OnboardingSlide] = [
        OnboardingSlide(id: .tune, title: "Tune your guitar", highlight: "anywhere, anytime",
                        subtitle: "Pluck a string and the needle shows how far off you are."),
        OnboardingSlide(id: .tunings, title: "Change tunings", highlight: "& instruments",
                        subtitle: "\(InstrumentLibrary.tuningCount) tunings for guitar, bass, ukulele and violin."),
        OnboardingSlide(id: .lessons, title: "Learn guitar with", highlight: "interactive lessons",
                        subtitle: "Six courses that listen while you play."),
        OnboardingSlide(id: .chords, title: "Every chord,", highlight: "drawn for you",
                        subtitle: "84 chord diagrams you can hear, plus a game to memorize them."),
    ]
    static let instrumentTitle = "What instrument are you tuning?"
    static let instrumentSubtitle = "You can change it any time on the tuner."
    static let microphoneTitle = "Allow access"
    static let microphoneHighlight = "to microphone"
    static let microphoneSubtitle = "We need to listen to your instrument to help you tune it and play. Sound never leaves your phone."
}
