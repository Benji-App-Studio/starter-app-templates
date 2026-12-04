import Foundation
import SwiftData

/// Circle posts stored with SwiftData on this device.
struct LocalCommunityService: CommunityService {
    let context: ModelContext

    func publish(title: String, body: String, category: CircleCategory) throws {
        context.insert(CirclePost(title: title, body: body, category: category))
        try context.save()
    }

    func toggleLike(_ post: CirclePost) throws {
        post.liked.toggle()
        try context.save()
    }

    func delete(_ post: CirclePost) throws {
        context.delete(post)
        try context.save()
    }
}
