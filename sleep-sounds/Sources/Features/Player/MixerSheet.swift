import SwiftData
import SwiftUI

/// The mix, opened from the mini player: every sound with its own level, Clear all, then the
/// panel with Set timer, play/pause and Save mix.
struct MixerSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.dismiss) private var dismiss
    @State private var showsTimer = false
    @State private var showsSave = false

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text("Sounds (\(mixer.sounds.count)/\(SoundLibrary.maxPerMix))")
                        .font(Theme.Typeface.cardTitle)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(mixer.sounds, id: \.id) { entry in
                        MixerRow(sound: SoundLibrary.sound(entry.id), level: entry.volume)
                            .id(entry.id)
                    }
                    MixNotice()
                    Button(action: addSounds) {
                        Label("Add sounds", systemImage: "plus")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .overlay {
                                RoundedRectangle(cornerRadius: Theme.Radius.control)
                                    .strokeBorder(Theme.accent.opacity(0.5), style: StrokeStyle(lineWidth: Theme.Stroke.selected, dash: Theme.Stroke.slotDash))
                            }
                    }
                    .buttonStyle(PressStyle())
                    if mixer.hasSounds {
                        Button("Clear all", action: mixer.clear)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .overlay { Capsule().strokeBorder(Theme.ink.opacity(0.3), lineWidth: Theme.Stroke.hairline) }
                            .contentShape(.capsule)
                            .buttonStyle(PressStyle())
                            .frame(maxWidth: .infinity)
                            .padding(.top, Theme.Spacing.xs)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.quick, value: mixer.sounds.map(\.id))
            }
            panel
        }
        .background { AppBackdrop() }
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.sheet)
        .sheet(isPresented: $showsTimer) {
            DurationSheet(target: .tonight, initialMinutes: mixer.timerMinutes)
        }
        .sheet(isPresented: $showsSave) {
            SaveMixSheet()
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Close", systemImage: "chevron.down") { dismiss() }
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
            VStack(spacing: 0) {
                Text(mixer.title)
                    .font(Theme.Typeface.cardTitle)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(SoundLibrary.count(mixer.sounds))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.md)
    }

    private var panel: some View {
        HStack(spacing: Theme.Spacing.sm) {
            MixerControl(title: "Set timer", value: timerValue, systemImage: "timer") { showsTimer = true }
            Button(mixer.isPlaying ? "Pause" : "Play", systemImage: mixer.isPlaying ? "pause.fill" : "play.fill") {
                mixer.isPlaying ? mixer.pause() : mixer.play()
            }
            .labelStyle(.iconOnly)
            .font(.title.weight(.semibold))
            .contentTransition(.symbolEffect(.replace))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .buttonStyle(DiscButtonStyle(diameter: Theme.Size.playButton, fill: Theme.onSky, foreground: Theme.discGlyph))
            .disabled(!mixer.hasSounds)
            .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
            MixerControl(title: "Save mix", systemImage: "heart") { showsSave = true }
                .disabled(!mixer.hasSounds)
                .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.lg)
        // An inset card like the reference's player panel, so the controls read as one instrument.
        .background(Theme.panel, in: .rect(cornerRadius: Theme.Radius.sheet))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.sheet).strokeBorder(Theme.onSky.opacity(0.12), lineWidth: Theme.Stroke.hairline) }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .sensoryFeedback(.impact(weight: .medium), trigger: mixer.isPlaying)
    }

    private var timerValue: String {
        if let remaining = mixer.remainingSeconds { return NightFormat.countdown(remaining) }
        return NightFormat.timer(mixer.timerMinutes)
    }

    private func addSounds() {
        model.tab = .sounds
        dismiss()
    }
}
