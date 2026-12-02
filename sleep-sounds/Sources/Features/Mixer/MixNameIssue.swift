import Foundation

/// What stands between the typed name and a saved mix, said under the name field.
enum MixNameIssue: Equatable {
    case empty
    case duplicate(String)
    case saveFailed

    var message: String {
        switch self {
        case .empty: "Give the mix a name to save it."
        case .duplicate(let name): "You already have a mix called “\(name)”. Pick another name."
        case .saveFailed: "The mix was not saved. Try again; if it keeps failing, restart the app."
        }
    }
}
