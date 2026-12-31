import Foundation

extension MascotPose {
    /// Where Biscuit does this.
    var scene: SceneArt {
        switch self {
        case .walk, .trot, .come, .fetch, .dropIt, .pulling, .barking, .spin, .celebrate, .bow: .park
        case .bath, .brushing, .vet: .bath
        case .sleepy, .relax: .night
        default: .home
        }
    }

    /// A good spot in that place for a page with only this pose.
    var spot: Double {
        switch scene {
        case .home: 0.33
        case .park: 0.62
        case .bath, .night: 0.5
        }
    }
}
