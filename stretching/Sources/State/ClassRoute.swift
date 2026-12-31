import Foundation

/// Opens a class page. `source` is the picture that was tapped: the page grows out of it. With a
/// program and a day, finishing the class marks that day done.
struct ClassRoute: Hashable {
    let classID: String
    var programID: String?
    var day: Int?
    var source = ""
}
