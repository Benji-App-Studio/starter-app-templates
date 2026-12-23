import SwiftUI

/// The adaptive page behind every tab: dawn peach to lilac in light, indigo to plum in dark.
struct PageBackground: View {
    var body: some View {
        Theme.pageGradient
            .ignoresSafeArea()
    }
}
