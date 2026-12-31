import SwiftUI

/// A program as a mat: one stripe a day, in the colour of its class. A day to come is pale, and it gets
/// its full colour when it is done. At `unrolled` 0 the mat is a closed roll.
struct ProgramMat: View, Animatable {
    let program: StretchProgram
    let completed: Set<Int>
    var height: CGFloat = 60
    var unrolled: Double = 1

    nonisolated var animatableData: Double {
        get { unrolled }
        set { unrolled = newValue }
    }

    private var stripes: [MatStripe] {
        program.days.map { day in
            let thread = day.stretchClass?.category.thread ?? Theme.accent
            return MatStripe(color: completed.contains(day.number) ? thread : thread.mix(with: MatStripe.undyed, by: 0.74), weight: 1)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let edge = proxy.size.width * unrolled
            WovenMat(stripes: stripes)
                .frame(width: proxy.size.width)
                .mask(alignment: .leading) { Rectangle().frame(width: edge) }
                .overlay(alignment: .leading) {
                    // The roll gets thinner as the mat gets longer, and is gone at the end.
                    if unrolled < 1 {
                        MatRoll(color: Color(light: 0xCDBFAC, dark: 0x54475B), thickness: 8 + 34 * (1 - unrolled))
                            .offset(x: min(edge, proxy.size.width - 8))
                    }
                }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
