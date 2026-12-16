import Foundation

/// Where the lesson reader is: reading a page, ticking the checklist, or celebrating.
enum ReaderStage: Hashable {
    case page(Int)
    case checklist
    case lessonDone
    case courseDone
}
