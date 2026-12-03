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
