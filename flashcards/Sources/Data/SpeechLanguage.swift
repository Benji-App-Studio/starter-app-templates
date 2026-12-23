import Foundation

/// Voices offered for text-to-speech. All speech runs on the device.
struct SpeechLanguage: Identifiable, Hashable {
    let id: String
    let name: String

    static let all: [SpeechLanguage] = [
        SpeechLanguage(id: "en-US", name: "English"),
        SpeechLanguage(id: "es-ES", name: "Spanish"),
        SpeechLanguage(id: "fr-FR", name: "French"),
        SpeechLanguage(id: "de-DE", name: "German"),
        SpeechLanguage(id: "it-IT", name: "Italian"),
        SpeechLanguage(id: "pt-PT", name: "Portuguese"),
        SpeechLanguage(id: "ja-JP", name: "Japanese"),
        SpeechLanguage(id: "ko-KR", name: "Korean"),
        SpeechLanguage(id: "zh-CN", name: "Chinese"),
        SpeechLanguage(id: "nl-NL", name: "Dutch"),
        SpeechLanguage(id: "sv-SE", name: "Swedish"),
        SpeechLanguage(id: "pl-PL", name: "Polish"),
    ]

    static func name(for id: String) -> String {
        all.first { $0.id == id }?.name ?? id
    }
}
