import Foundation

enum MascotPose: String, CaseIterable, Sendable {
    case welcome, cheer, phone, flag, chef, think, star, bell, water, gift

    var assetName: String { "pip-\(rawValue)" }
}
