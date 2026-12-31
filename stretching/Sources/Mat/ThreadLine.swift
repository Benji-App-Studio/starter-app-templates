import SwiftUI

/// A narrow woven line in the colour a class adds to your mat.
struct ThreadLine: View {
    let category: ClassCategory

    var body: some View {
        WovenMat(stripes: [MatStripe(color: category.thread, weight: 1)], fringe: 0)
            .frame(height: 6)
    }
}
