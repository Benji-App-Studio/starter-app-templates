import Foundation

enum MascotPose: String, CaseIterable, Sendable {
    case welcome, cheer, phone, flag, chef, think, star, bell, water, gift
    /// The statement scenes: the four "Do you relate?" quotes and the three "Do you want…?" asks.
    case mirror, puzzled, tired, burger, scale, calendar, calm

    var assetName: String { "pip-\(rawValue)" }
}
