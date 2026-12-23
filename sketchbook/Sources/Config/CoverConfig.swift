import Foundation

/// Cover art a journal can wear, and the cloth band colours. Asset names live in
/// `Resources/Assets.xcassets`; swap the art there and keep the names.
enum CoverConfig {
    static let covers: [String] = [
        "cover-hills", "cover-leaves", "cover-waves", "cover-moon",
        "cover-lemons", "cover-shapes", "cover-cat", "cover-mountains",
    ]

    static let bands: [UInt32] = [
        0xE8A030, 0xC2553A, 0x2F5D50, 0x23395B, 0x6B4E9B, 0x1C1A17, 0xB98B5A, 0x8FA89A,
    ]

    /// Cover for the next new journal: cycles through the list so the shelf stays varied.
    static func cover(after count: Int) -> String {
        covers[count % covers.count]
    }

    static func band(after count: Int) -> UInt32 {
        bands[count % bands.count]
    }
}
