import SwiftData
import SwiftUI

/// Your name and a few counts from your journals. All of it stays on this phone.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Query private var journals: [Journal]
    @Query private var pages: [Page]

    private var userJournals: Int { journals.filter { $0.kind != .tutorial }.count }
    private var drawnPages: Int { pages.filter { !$0.isBlank && $0.tutorialStepID == nil }.count }
    private var promptPages: Int { pages.filter { $0.prompt != nil && !$0.isBlank && $0.journal?.kind == .user }.count }

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: Theme.Spacing.sm) {
                        Avatar(name: model.profileName, size: 84)
                        Text("Drawing since \(model.profileSince.formatted(.dateTime.day().month(.wide).year()))")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }
            Section("Name") {
                TextField("Your name", text: $model.profileName)
                    .textContentType(.givenName)
                    .submitLabel(.done)
            }
            Section("Your drawing") {
                LabeledContent("Journals", value: "\(userJournals)")
                LabeledContent("Pages drawn", value: "\(drawnPages)")
                LabeledContent("Daily prompts done", value: "\(promptPages)")
                LabeledContent("Plan", value: model.entitled ? "Pro" : "Free")
            }
            .monospacedDigit()
            Section {
            } footer: {
                Text("There is no account. Your profile lives on this phone and is removed by Delete my data.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Profile")
    }
}
