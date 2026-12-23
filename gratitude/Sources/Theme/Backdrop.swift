import SwiftUI

/// The page colour behind every screen.
struct Backdrop: View {
    var body: some View {
        Theme.background.ignoresSafeArea()
    }
}
