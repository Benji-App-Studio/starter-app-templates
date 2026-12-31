import Foundation

/// Biscuit's poses. Each case has a `biscuit-*` image set in the asset catalog and a clip with the same
/// name in `Resources/Motion`.
nonisolated enum MascotPose: String, CaseIterable, Sendable, Codable {
    case welcome, celebrate, sit, stand, down, stay, come, leaveIt, highFive, paw, sitPretty, spin, rollOver, bow, fetch, dropIt
    case name, touch, place, chewing, pulling, barking, nipping, alone, potty, bath, brushing, relax, sleepy
    case walk, trot, vet, reading, bell, trophy, clicker, shelter, phone

    /// How much of a clip's frame the still fills.
    static let partOfClip: CGFloat = 0.84

    /// Two clips start on another pose's still.
    var assetName: String {
        switch self {
        case .dropIt: "biscuit-fetch"
        case .name: "biscuit-sit"
        default: "biscuit-\(rawValue)"
        }
    }

    var clip: URL? {
        Bundle.main.url(forResource: "biscuit-\(rawValue)", withExtension: "mov")
    }

    /// Where Biscuit touches the ground, from the top of the picture. A stage puts this line on its floor.
    var ground: CGFloat {
        switch self {
        case .sleepy: 0.76
        case .place, .pulling: 0.80
        case .rollOver: 0.815
        // His picture is a leap; this is where he lands.
        case .celebrate: 0.982
        case .chewing, .potty, .down, .spin, .bow, .leaveIt: 0.83
        case .barking, .fetch, .dropIt, .walk, .relax, .paw, .phone, .touch, .nipping: 0.845
        case .brushing, .trophy, .welcome, .come: 0.862
        case .bath, .alone, .bell, .stay, .highFive, .reading: 0.875
        case .clicker, .shelter: 0.90
        case .trot, .sit, .name, .stand, .sitPretty, .vet: 0.92
        }
    }
}
