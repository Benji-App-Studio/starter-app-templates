import SwiftUI

struct CravingDoneStep: View {
    var body: some View {
        ViewThatFits(in: .vertical) {
            CravingDoneMessage()
                .frame(maxHeight: .infinity)
            ScrollView {
                CravingDoneMessage()
            }
        }
    }
}
