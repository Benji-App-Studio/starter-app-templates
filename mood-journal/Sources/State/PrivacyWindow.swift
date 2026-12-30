import SwiftUI
import UIKit

/// A window of its own for the passcode screen and the privacy cover. Sheets and full-screen covers
/// draw above the root view, so a lock inside the root view would sit behind an open journal entry.
final class PrivacyWindow {
    private var window: UIWindow?

    func show(_ content: some View) {
        guard window == nil, let scene = Self.scene else { return }
        // An open field would keep its keyboard above the lock.
        scene.keyWindow?.endEditing(true)
        let host = UIHostingController(rootView: content)
        host.view.backgroundColor = .clear
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.rootViewController = host
        // VoiceOver must not read what the lock covers.
        scene.windows.forEach { $0.accessibilityElementsHidden = $0 !== window }
        window.makeKeyAndVisible()
        self.window = window
    }

    func hide() {
        guard let window else { return }
        self.window = nil
        UIView.animate(withDuration: Motion.lockFade) {
            window.alpha = 0
        } completion: { _ in
            window.isHidden = true
        }
        Self.scene?.windows.forEach { $0.accessibilityElementsHidden = false }
        Self.scene?.windows.first { $0 !== window }?.makeKey()
    }

    private static var scene: UIWindowScene? {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    }
}
