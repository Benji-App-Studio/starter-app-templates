import AVFoundation
import SwiftUI

/// The voice used by Read aloud. Tapping a voice selects it and speaks a line with it.
struct VoiceView: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(Speaker.self) private var speaker
    @State private var voices: [AVSpeechSynthesisVoice] = []

    private let sample = "I can do the next small thing."

    var body: some View {
        List {
            Section {
                VoiceRow(name: "System default", detail: "Follows your phone's language", isSelected: settings.state.voiceID == nil) {
                    pick(nil)
                }
            }
            Section("English voices on this phone") {
                ForEach(voices, id: \.identifier) { voice in
                    VoiceRow(name: voice.name, detail: voice.language, isSelected: settings.state.voiceID == voice.identifier) {
                        pick(voice.identifier)
                    }
                }
            }
        }
        .profileList()
        .navigationTitle("Voice")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { voices = Speaker.voices }
        .onDisappear { speaker.stop() }
        .sensoryFeedback(.selection, trigger: settings.state.voiceID)
    }

    private func pick(_ id: String?) {
        settings.state.voiceID = id
        speaker.speak(sample, voiceID: id)
    }
}

private struct VoiceRow: View {
    let name: String
    let detail: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                }
                Spacer()
                SelectionMark(isSelected: isSelected)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
