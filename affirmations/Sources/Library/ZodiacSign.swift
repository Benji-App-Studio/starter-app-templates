import Foundation

/// The twelve signs, in the order the library is written (`sign` in `affirmations.json`).
enum ZodiacSign: String, CaseIterable, Identifiable, Sendable {
    case capricorn, aquarius, pisces, aries, taurus, gemini, cancer, leo, virgo, libra, scorpio, sagittarius

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}
