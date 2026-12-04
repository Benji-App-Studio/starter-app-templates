import SwiftUI

/// Pins the primary button to the bottom over a fade of the page, so long or large-type pages scroll
/// underneath it.
struct FooterButton: ViewModifier {
    let title: String
    var isEnabled = true
    var isLoading = false
    let action: () -> Void

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: title, isLoading: isLoading, isEnabled: isEnabled, action: action)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(alignment: .top) {
                    LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .center)
                        .ignoresSafeArea()
                }
        }
    }
}

extension View {
    func footerButton(_ title: String, isEnabled: Bool = true, isLoading: Bool = false, action: @escaping () -> Void) -> some View {
        modifier(FooterButton(title: title, isEnabled: isEnabled, isLoading: isLoading, action: action))
    }
}
