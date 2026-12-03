import Foundation

/// What one finished session baked.
struct Reward: Codable, Equatable, Sendable {
    let cookies: Int
    let pies: Int
}
