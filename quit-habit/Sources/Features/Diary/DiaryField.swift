import Foundation

/// A labelled value on an entry's detail page.
struct DiaryField: Identifiable {
    let label: String
    let value: String

    var id: String { label }
}
