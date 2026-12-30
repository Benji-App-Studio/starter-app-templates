import SwiftUI

/// Rounded type whose size can be animated: the text itself grows or shrinks, one size after another.
struct GrowingType: ViewModifier, Animatable {
    var size: Double
    let weight: Font.Weight

    var animatableData: Double {
        get { size }
        set { size = newValue }
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight, design: .rounded))
    }
}
