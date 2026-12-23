import SwiftData
import SwiftUI

/// Sets the four-digit code and lists which journals are private. Part of Pro.
struct PrivateJournalsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Journal.sortIndex) private var journals: [Journal]
    @State private var showsCreate = false
    @State private var showsPaywall = false
    @State private var hasCode = PasscodeStore.isSet
    @State private var confirmsRemove = false
    @State private var showsUnlock = false

    /// Changing the code or which journals are private needs the current code.
    private var locked: Bool { hasCode && !model.privateUnlocked }

    var body: some View {
        Form {
            if !hasCode {
                Section {
                    PrivateJournalsIntro()
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            Section {
                if locked {
                    Button("Enter your code to manage", systemImage: "lock.fill") { showsUnlock = true }
                } else if hasCode {
                    Button("Change code", systemImage: "key.fill") { showsCreate = true }
                    Button("Turn off private journals", systemImage: "lock.open.fill", role: .destructive) { confirmsRemove = true }
                        .labelStyle(SettingsIconLabelStyle(fill: Theme.danger.opacity(0.14), glyph: Theme.danger))
                        .foregroundStyle(Theme.danger)
                } else {
                    Button("Set a code", systemImage: "lock.fill") {
                        if model.entitled { showsCreate = true } else { showsPaywall = true }
                    }
                }
            } footer: {
                Text(hasCode
                    ? "Private journals show a frosted cover on Home and open with your code. The code is kept in this phone's Keychain."
                    : "The code is kept in this phone's Keychain and cannot be recovered, only reset.")
            }
            if hasCode && !locked {
                Section("Journals") {
                    ForEach(journals.filter { $0.kind != .tutorial }) { journal in
                        @Bindable var journal = journal
                        Toggle(journal.title, isOn: $journal.isPrivate)
                    }
                }
            }
        }
        .tint(Theme.accent)
        .labelStyle(SettingsIconLabelStyle())
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Private journals")
        .sheet(isPresented: $showsCreate) {
            PasscodeSheet(mode: .create) {
                hasCode = PasscodeStore.isSet
                model.privateUnlocked = hasCode
                showsCreate = false
            }
            .dynamicTypeSize(...Theme.typeLimit)
        }
        .sheet(isPresented: $showsUnlock) {
            PasscodeSheet(mode: .unlock) {
                model.privateUnlocked = true
                showsUnlock = false
            }
            .dynamicTypeSize(...Theme.typeLimit)
        }
        .paywallCover($showsPaywall)
        .confirmationDialog("Turn off private journals?", isPresented: $confirmsRemove, titleVisibility: .visible) {
            Button("Turn off", role: .destructive) {
                PasscodeStore.clear()
                for journal in journals { journal.isPrivate = false }
                try? context.save()
                hasCode = false
            }
        } message: {
            Text("The code is removed and every journal becomes visible.")
        }
    }
}
