import SwiftUI

/// A flow header with a scrolling page under it. Rows fade out just below the header, so they are never
/// cut by a line and never run behind the button.
struct UnderHeader: ViewModifier {
    let header: FlowHeader

    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            header
            content.mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Spacing.md)
                    Color.black
                }
                .ignoresSafeArea()
            }
        }
    }
}

extension View {
    func under(_ header: FlowHeader) -> some View {
        modifier(UnderHeader(header: header))
    }
}
