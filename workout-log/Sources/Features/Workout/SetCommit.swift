import Foundation

/// A set just checked off, for the commit haptic: a firm thud, or the success pattern for a record.
struct SetCommit: Equatable {
    let count: Int
    let isRecord: Bool
}
