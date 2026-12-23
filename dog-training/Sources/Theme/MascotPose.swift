import Foundation

/// Biscuit's poses. Each case has a `biscuit-*` image set in the asset catalog.
enum MascotPose: String, CaseIterable, Sendable, Codable {
    case welcome, celebrate, sit, down, stay, come, leaveIt, highFive, paw, spin, rollOver, bow, fetch
    case touch, place, chewing, pulling, barking, nipping, alone, potty, bath, brushing, relax, sleepy
    case walk, vet, reading, bell, trophy, clicker, shelter, phone

    var assetName: String { "biscuit-\(rawValue)" }
}
