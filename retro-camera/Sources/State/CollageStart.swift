import Foundation

/// A collage to start: the template and the paper it opens on.
struct CollageStart: Identifiable, Hashable {
    let layout: CollageLayout
    var paper = CollagePaper.cream
    var id: String { "\(layout.rawValue)-\(paper.rawValue)" }
}
