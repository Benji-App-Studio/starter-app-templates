import SwiftUI

/// Background, soundscape, phase tone, breath haptics and the spoken cue. Changes apply at once
/// and become the defaults for the next session.
struct SessionSoundSheet: View {
    var onSoundscapeChange: () -> Void = {}
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var profile = profile
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    group("Background") {
                        ForEach(Backdrop.allCases) { backdrop in
                            Button {
                                profile.backdrop = backdrop
                            } label: {
                                VStack(spacing: Theme.Spacing.xs) {
                                    Circle()
                                        .fill(RadialGradient(colors: backdrop.colors.reversed(), center: .init(x: 0.35, y: 0.3),
                                                             startRadius: 1, endRadius: 30))
                                        .frame(width: 40, height: 40)
                                        .overlay { Circle().strokeBorder(.white.opacity(0.3), lineWidth: 1) }
                                    Text(backdrop.title)
                                        .font(Theme.Typeface.label)
                                }
                                .frame(maxWidth: .infinity, minHeight: 76)
                                .foregroundStyle(profile.backdrop == backdrop ? Theme.Dusk.onLight : Theme.Dusk.ink)
                                .background(profile.backdrop == backdrop ? Color.white : Theme.Dusk.card,
                                            in: .rect(cornerRadius: Theme.Radius.control))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityAddTraits(profile.backdrop == backdrop ? .isSelected : [])
                        }
                    }
                    group("Soundscape") {
                        ForEach(Soundscape.allCases) { scape in
                            ChoiceTile(title: scape.title, symbol: scape.symbol, isSelected: profile.soundscape == scape) {
                                profile.soundscape = scape
                                onSoundscapeChange()
                            }
                        }
                    }
                    group("Breath tone") {
                        ForEach(Tone.allCases) { tone in
                            ChoiceTile(title: tone.title, symbol: tone.symbol, isSelected: profile.tone == tone) {
                                profile.tone = tone
                            }
                        }
                    }
                    group("Breath haptics") {
                        ChoiceTile(title: "On", symbol: "iphone.radiowaves.left.and.right", isSelected: profile.vibration) {
                            profile.vibration = true
                        }
                        ChoiceTile(title: "Off", symbol: "iphone.slash", isSelected: !profile.vibration) {
                            profile.vibration = false
                        }
                    }
                    group("Spoken cue") {
                        ChoiceTile(title: "On", symbol: "person.wave.2", isSelected: profile.voice) {
                            profile.voice = true
                        }
                        ChoiceTile(title: "Off", symbol: "speaker.slash", isSelected: !profile.voice) {
                            profile.voice = false
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.Dusk.top.opacity(0.6))
            .navigationTitle("Sound and feel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: [profile.backdrop.rawValue, profile.soundscape.rawValue,
                                                   profile.tone.rawValue, "\(profile.vibration)", "\(profile.voice)"])
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(.ultraThinMaterial)
        .preferredColorScheme(.dark)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.Dusk.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Theme.Spacing.sm, content: content)
        }
    }
}
