import Foundation
import SwiftData

/// One daily check-in: main emotion (or indifferent), up to three finer words, a note and confidence.
@Model
final class CheckIn {
    var date: Date
    /// `CheckInEmotion` raw value; nil means "I'm feeling indifferent today".
    var emotion: String?
    var details: [String]
    var because: String
    /// `Confidence` raw value; nil means "I prefer not to answer today".
    var confidence: Int?

    init(date: Date = .now, emotion: String?, details: [String], because: String, confidence: Int?) {
        self.date = date
        self.emotion = emotion
        self.details = details
        self.because = because
        self.confidence = confidence
    }

    var emotionValue: CheckInEmotion? { emotion.flatMap(CheckInEmotion.init(rawValue:)) }
    var confidenceValue: Confidence? { confidence.flatMap(Confidence.init(rawValue:)) }
}
