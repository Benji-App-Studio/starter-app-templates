import Foundation
import SwiftData

/// Where Circle posts go. The template ships `LocalCommunityService`, which keeps posts on this
/// iPhone; connect your own backend by writing another implementation.
protocol CommunityService {
    func publish(title: String, body: String, category: CircleCategory) throws
    func toggleLike(_ post: CirclePost) throws
    func delete(_ post: CirclePost) throws
}
