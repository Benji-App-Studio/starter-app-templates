import Foundation

/// Picks the color of words on a color that the app's owner can change.
enum Readable {
    /// `first` when it can be read on `ground`, or else `second`.
    static func on(_ ground: UInt32, _ first: UInt32, or second: UInt32) -> UInt32 {
        contrast(ground, first) >= 3.5 || contrast(ground, first) > contrast(ground, second) ? first : second
    }

    /// 1 (the same) to 21 (black on white), as the web's reading rules count it.
    static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let lights = [light(a), light(b)].sorted()
        return (lights[1] + 0.05) / (lights[0] + 0.05)
    }

    private static func light(_ rgb: UInt32) -> Double {
        func part(_ shift: UInt32) -> Double {
            let value = Double((rgb >> shift) & 0xFF) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * part(16) + 0.7152 * part(8) + 0.0722 * part(0)
    }
}
