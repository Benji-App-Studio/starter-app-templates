import Foundation

/// Where the lesson reader is: reading a page, ticking the checklist, rating, or celebrating.
enum ReaderStage: Hashable {
    case page(Int)
    case checklist
    case rating
    case lessonDone
    case courseDone
}
