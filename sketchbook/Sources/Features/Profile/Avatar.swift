import SwiftUI

/// Initials on a marigold disc. A pencil mark when there is no name yet.
struct Avatar: View {
    let name: String
    let size: CGFloat

    private var initials: String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }

    var body: some View {
        ZStack {
            Circle().fill(Theme.accent)
            if initials.isEmpty {
                Image(systemName: "pencil.and.scribble")
                    .font(.system(size: size * 0.38, weight: .semibold))
            } else {
                Text(initials)
                    .font(.system(size: size * 0.38, weight: .bold, design: .serif))
            }
        }
        .foregroundStyle(Theme.onAccent)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
