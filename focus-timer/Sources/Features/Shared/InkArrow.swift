import SwiftUI

/// A coral arrowhead with a plum outline: the filled symbol under its outline, in a full touch target.
struct InkArrow: View {
    let symbol: String
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            Image(systemName: "\(symbol).fill").foregroundStyle(Theme.coral)
            Image(systemName: symbol).foregroundStyle(Theme.ink)
        }
        .font(.system(size: size, weight: .bold))
        .frame(width: Theme.Size.hit, height: Theme.Size.hit)
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }
}
