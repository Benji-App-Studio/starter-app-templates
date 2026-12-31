import SwiftUI

extension View {
    /// The sheet of paper with round corners that lies over the lower part of the room.
    func paper() -> some View {
        background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                .fill(Theme.background)
                .ignoresSafeArea()
        }
    }
}
