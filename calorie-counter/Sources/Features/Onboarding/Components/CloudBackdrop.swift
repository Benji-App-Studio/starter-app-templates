import SwiftUI

/// The sky behind prediction screens: a pale wash with two soft clouds drawn in code.
struct CloudBackdrop: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Theme.skyTint
                cloud.frame(width: 120, height: 48).position(x: 40, y: 70)
                cloud.frame(width: 150, height: 56).position(x: proxy.size.width - 30, y: 130)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var cloud: some View {
        ZStack {
            Capsule().fill(Theme.surface).frame(height: 32).offset(y: 10)
            Circle().fill(Theme.surface).frame(width: 44).offset(x: -18, y: -2)
            Circle().fill(Theme.surface).frame(width: 56).offset(x: 14, y: -8)
        }
        .opacity(0.9)
    }
}
