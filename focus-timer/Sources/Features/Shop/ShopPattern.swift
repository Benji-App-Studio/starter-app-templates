import SwiftUI

/// The shop's wallpaper: little rows of cookies on strawberry pink.
struct ShopPattern: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 56
            var row = 0
            var y: CGFloat = 0
            while y < size.height + step {
                var x: CGFloat = row.isMultiple(of: 2) ? 0 : step / 2
                while x < size.width + step {
                    let rect = CGRect(x: x - 9, y: y - 9, width: 18, height: 18)
                    context.fill(Path(ellipseIn: rect), with: .color(Theme.shopPattern))
                    x += step
                }
                y += step * 0.75
                row += 1
            }
        }
        .background(Theme.shopBackground)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
