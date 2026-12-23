import SwiftUI

struct YoureInView: View {
    let onNext: () -> Void

    @State private var shown = 0

    var body: some View {
        StepScaffold(title: "You're in!", subtitle: "Your code is applied. The special price is waiting on the next screen.", centered: true, placement: .center) {
            Mascot(pose: .cheer, size: Theme.Size.heroArt)
        } footer: {
            PrimaryButton(title: "See my price", action: onNext)
        }
        .sensoryFeedback(.success, trigger: shown)
        .onAppear { shown += 1 }
    }
}
