import SwiftUI

/// The instrument's headstock with a note button for each string beside its tuning peg, like the
/// reference: low strings on the left from the nut up, high strings on the right. Left-handed mode
/// mirrors the art and swaps the sides.
struct HeadstockView: View {
    let instrument: Instrument
    let tuning: Tuning
    let activeString: Int?
    let tunedStrings: Set<Int>
    let leftHanded: Bool
    let onTap: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Left column top to bottom: the low strings, the lowest nearest the nut.
    private var leftStrings: [Int] {
        Array((0..<min(instrument.leftCount, tuning.notes.count)).reversed())
    }

    private var rightStrings: [Int] {
        Array(min(instrument.leftCount, tuning.notes.count)..<tuning.notes.count)
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            column(leftHanded ? rightStrings : leftStrings)
            Image(instrument.headstock)
                .resizable()
                .scaledToFit()
                .scaleEffect(x: leftHanded ? -1 : 1, y: 1)
                .frame(height: Theme.Size.headstockHeight)
                .background {
                    // A soft stage light behind the wood.
                    Ellipse()
                        .fill(RadialGradient(colors: [Theme.accent.opacity(0.16), .clear], center: .center,
                                             startRadius: 0, endRadius: Theme.Size.headstockHeight * 0.5))
                        .frame(width: Theme.Size.headstockHeight * 0.9, height: Theme.Size.headstockHeight)
                }
                .accessibilityHidden(true)
                .id(instrument.id)
                .transition(.opacity)
            column(leftHanded ? leftStrings : rightStrings)
        }
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: instrument.id)
        .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: activeString)
        .animation(Motion.animation(Motion.feedback, reduceMotion: reduceMotion), value: tunedStrings)
    }

    private func column(_ strings: [Int]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(strings.enumerated()), id: \.element) { position, index in
                if position > 0 { Spacer(minLength: Theme.Spacing.xs) }
                StringButton(name: PitchMath.name(midi: tuning.notes[index]),
                             isActive: activeString == index,
                             isTuned: tunedStrings.contains(index)) {
                    onTap(index)
                }
                .accessibilityIdentifier("string-\(index)")
            }
        }
        .padding(.top, Theme.Size.headstockHeight * 0.06)
        .frame(height: Theme.Size.headstockHeight * 0.76, alignment: .top)
        .frame(width: Theme.Size.stringButton + Theme.Spacing.xs)
    }
}
