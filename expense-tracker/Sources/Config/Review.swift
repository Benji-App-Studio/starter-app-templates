import Foundation

struct Review: Identifiable {
    var id: String { author + title }
    let title: String
    let text: String
    let author: String
}
