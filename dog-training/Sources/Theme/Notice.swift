import SwiftUI

/// A titled message shown on a centred card with one OK button (purchase results, locked steps).
/// `pose` puts Biscuit above the title.
struct Notice: Equatable {
    let title: String
    let message: String
    var pose: MascotPose?
}

extension View {
    /// Shows `notice` on a centred card while it is non-nil and clears it when the card closes.
    func noticeAlert(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeAlert(notice: notice))
    }
}

private struct NoticeAlert: ViewModifier {
    @Binding var notice: Notice?
    @State private var isPresented = false
    /// Kept while the card fades out, after `notice` is cleared.
    @State private var shown: Notice?

    func body(content: Content) -> some View {
        content
            .onChange(of: notice) { _, new in
                if let new { shown = new }
                isPresented = new != nil
            }
            .centeredCard(isPresented: $isPresented) {
                if let shown {
                    NoticeCard(notice: shown) { notice = nil }
                }
            }
    }
}
