import Foundation

/// Opens a program page. `source` is the mat that was tapped: the page grows out of it.
struct ProgramRoute: Hashable {
    let programID: String
    var source = ""
}
