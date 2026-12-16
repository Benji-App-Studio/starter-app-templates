import SwiftUI

/// One button in a `CenteredDialog`: Cancel and Go Back are `.cancel`, Delete and Log out are
/// `.destructive`.
struct DialogAction: Identifiable {
    enum Role { case cancel, plain, destructive }

    let title: String
    var role: Role = .plain
    var action: () -> Void = {}

    var id: String { title }
}
