import SwiftUI

/// Dashboard layout traits per card.
extension CardKind {
    /// Growth and the baby's Health card only hold links to their own screens; they have no latest entry.
    var isLinkCard: Bool { self == .growth || self == .health }

    /// Cards whose latest entry reads as a short line (a first, a journal title) rather than a big statement.
    var usesCompactLatest: Bool { self == .firsts || self == .journal || self == .parentHealth }
}
