import SwiftUI

/// The morning sky behind onboarding and the + menu: a soft vertical wash, with optional hills art.
struct SkyBackground: View {
    var showsHills = false

    var body: some View {
        LinearGradient(colors: [Theme.skyTop, Theme.skyBottom], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .bottom) {
                if showsHills {
                    Art.skyHills.image
                        .resizable()
                        .scaledToFill()
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .opacity(0.9)
                }
            }
            .ignoresSafeArea()
    }
}
