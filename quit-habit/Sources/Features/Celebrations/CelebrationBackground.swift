import SwiftUI

/// The deep sky behind trophy and goal moments.
struct CelebrationBackground: View {
    var body: some View {
        LinearGradient(colors: [Theme.celebrationTop, Theme.celebrationBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
