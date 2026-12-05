import SwiftUI

/// The list of relationships, picked with a tap that closes the sheet.
struct RelationshipSheet: View {
    @Binding var selection: Relationship
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(Relationship.allCases) { relationship in
                Button {
                    selection = relationship
                    dismiss()
                } label: {
                    HStack {
                        Text(relationship.title).foregroundStyle(Theme.ink)
                        Spacer()
                        if relationship == selection {
                            Image(systemName: "checkmark").foregroundStyle(Theme.accent)
                        }
                    }
                }
            }
            .navigationTitle("Relationship to baby")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
        .sensoryFeedback(.selection, trigger: selection)
    }
}
