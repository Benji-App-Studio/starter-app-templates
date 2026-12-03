import Foundation

/// What a tap on a sound or a mix does, in one place for every tab: locked sounds open the
/// paywall, a full mix says so, anything else changes the mix and starts it.
enum Playback {
    /// Adds the sound to the mix (and starts playing) or takes it out. Returns a notice when the
    /// mix is already full.
    @discardableResult
    static func tap(_ sound: Sound, model: AppModel, mixer: Mixer) -> Notice? {
        guard model.canPlay(sound) else {
            model.presentsPaywall = true
            return nil
        }
        let inMix = mixer.volume(of: sound.id) != nil
        if !inMix, mixer.sounds.count >= SoundLibrary.maxPerMix {
            return Notice(title: "Your mix is full", message: "A mix holds up to \(SoundLibrary.maxPerMix) sounds. Take one out in the mixer to add another.")
        }
        if !mixer.hasSounds {
            mixer.title = "My mix"
        }
        mixer.toggle(sound.id)
        if mixer.hasSounds, !mixer.isPlaying {
            mixer.play()
        }
        return nil
    }

    /// Loads a curated mix with its timer and plays it, or opens the paywall if it holds a locked sound.
    static func start(_ mix: CuratedMix, model: AppModel, mixer: Mixer) {
        guard model.entitled || mix.isFree else {
            model.presentsPaywall = true
            return
        }
        mixer.load(mix.sounds, timerMinutes: mix.timerMinutes)
        mixer.title = mix.title
        mixer.play()
    }

    /// Loads a mix the person saved.
    static func start(_ mix: SavedMix, model: AppModel, mixer: Mixer) {
        let locked = mix.sounds.contains { !model.canPlay(SoundLibrary.sound($0.id)) }
        guard !locked else {
            model.presentsPaywall = true
            return
        }
        mixer.load(mix.sounds, timerMinutes: mix.timerMinutes)
        mixer.title = mix.name
        mixer.play()
    }
}
