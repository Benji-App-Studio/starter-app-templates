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

    func body(content: Content) -> some View {
        content.centeredCard(item: $notice) { shown in
            NoticeCard(notice: shown) { notice = nil }
        }
    }
}
