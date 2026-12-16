import SwiftUI

/// "Got an invite code?" A code from `PaywallConfig.inviteCodes` unlocks the offer price.
struct InviteCodeView: View {
    let onAccepted: () -> Void
    let onSkip: () -> Void

    @Environment(AppModel.self) private var model
    @State private var showsEntry = false

    var body: some View {
        StepScaffold(title: "Got an invite code?", subtitle: "A friend's code unlocks a special price on your plan.", centered: true, placement: .center) {
            Mascot(pose: .gift, size: Theme.Size.heroArt)
        } footer: {
            PrimaryButton(title: "Enter code") { showsEntry = true }
            LinkButton(title: "I don't have a code", action: onSkip)
        }
        .sheet(isPresented: $showsEntry) {
            CodeEntrySheet { code in
                model.redeemedCode = code
                showsEntry = false
                onAccepted()
            }
        }
    }
}
