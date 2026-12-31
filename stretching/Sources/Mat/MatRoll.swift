import SwiftUI

/// The rolled-up end of a mat, seen from above.
struct MatRoll: View {
    let color: Color
    var thickness: CGFloat = 22

    var body: some View {
        RoundedRectangle(cornerRadius: min(7, thickness / 3))
            .fill(color)
            .overlay {
                LinearGradient(stops: [.init(color: .black.opacity(0.28), location: 0), .init(color: .white.opacity(0.28), location: 0.38),
                                       .init(color: .black.opacity(0.05), location: 0.7), .init(color: .black.opacity(0.34), location: 1)],
                               startPoint: .leading, endPoint: .trailing)
                    .clipShape(.rect(cornerRadius: min(7, thickness / 3)))
            }
            .frame(width: thickness)
            .padding(.vertical, -3)
            .shadow(color: .black.opacity(0.22), radius: 4, x: 2, y: 1)
            .accessibilityHidden(true)
    }
}
