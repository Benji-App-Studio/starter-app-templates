import SwiftUI

extension Binding where Value == Bool {
    /// Presents while `condition` holds; a dismissal runs `dismissed`.
    init(isPresented condition: Bool, dismissed: @escaping () -> Void) {
        self.init {
            condition
        } set: { isPresented in
            if !isPresented { dismissed() }
        }
    }
}

extension Binding where Value == Bool {
    /// A switch over something that is not a plain Bool.
    init(isOn: Bool, set: @escaping (Bool) -> Void) {
        self.init { isOn } set: { set($0) }
    }
}
