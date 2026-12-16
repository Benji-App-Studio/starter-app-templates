import SwiftUI
import UIKit

/// Navigation titles in the app's voice: a medium serif in ink, the large title left-aligned at
/// the top of every list page like the paper sheets, the inline one a smaller serif.
enum NavigationTitleStyle {
    static func apply() {
        let ink = UIColor(Theme.ink)
        let bar = UINavigationBar.appearance()
        bar.largeTitleTextAttributes = [.font: serif(size: 30, style: .largeTitle, weight: .medium), .foregroundColor: ink]
        bar.titleTextAttributes = [.font: serif(size: 17, style: .headline, weight: .semibold), .foregroundColor: ink]
    }

    private static func serif(size: CGFloat, style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let descriptor = base.fontDescriptor.withDesign(.serif) ?? base.fontDescriptor
        return UIFontMetrics(forTextStyle: style).scaledFont(for: UIFont(descriptor: descriptor, size: size))
    }
}
