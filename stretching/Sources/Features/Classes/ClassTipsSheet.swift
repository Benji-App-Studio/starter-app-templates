import SwiftUI

/// "Please read" before a class: a few safety and comfort tips, with Don't show this again.
struct ClassTipsSheet: View {
    let onStart: () -> Void
    @Environment(AppModel.self) private var model
    @State private var hideNextTime = false

    private let tips: [(String, String)] = [
        ("wind", "Breathe slowly. Stretch to a gentle pull, never to pain."),
        ("speaker.wave.2", "Noa talks you through each pose. Turn your sound on, or read the cues on screen."),
        ("arrow.left.arrow.right", "Sided poses switch halfway. You will hear \"switch sides\" and feel a tap."),
        ("cross.case", "If you have an injury or a health condition, check with a professional first."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Please read")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(tips, id: \.1) { tip in
                    Label {
                        Text(tip.1).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: tip.0).foregroundStyle(Theme.accent).accessibilityHidden(true)
                    }
                    .font(Theme.Typeface.body)
                }
            }
            Toggle("Don't show this again", isOn: $hideNextTime)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: 0)
            PrimaryButton(title: "Start") {
                if hideNextTime { model.showsClassTips = false }
                onStart()
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.large])
    }
}
