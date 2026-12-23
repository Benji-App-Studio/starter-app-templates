import SwiftData
import SwiftUI

/// Children, the parent's own profile, and whether the parent's recovery is tracked too.
struct FamilyView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @State private var editing: Baby?
    @State private var addsChild = false
    @State private var editsProfile = false

    private var youSubtitle: String {
        "Your profile · \(model.relationship.title)"
    }

    var body: some View {
        @Bindable var model = model
        AccountPage(title: "Family") {
            AccountSectionTitle(text: "Children")
            FormGroup {
                ForEach(babies) { baby in
                    Button { editing = baby } label: {
                        AccountRowLabel(title: baby.name, subtitle: Format.age(birth: baby.birthDate, isBorn: baby.isBorn))
                    }
                }
                Button { addsChild = true } label: { AccountActionLabel(title: "Add child") }
            }
            .buttonStyle(.plain)

            AccountSectionTitle(text: "You")
            FormGroup {
                Button { editsProfile = true } label: {
                    AccountRowLabel(title: model.parentName.isEmpty ? model.relationship.title : model.parentName, subtitle: youSubtitle)
                }
                .buttonStyle(.plain)
                AccountToggleRow(title: "Track postpartum health",
                                 subtitle: "Your own recovery, sleep and mood, beside your baby's.",
                                 isOn: $model.tracksPostpartum)
            }
            AccountFootnote(text: "Postpartum tracking is kept only on this iPhone, like everything else in \(AppConfig.name).")
        }
        .sheet(item: $editing) { ChildEditor(baby: $0) }
        .sheet(isPresented: $addsChild) { ChildEditor(baby: nil) }
        .sheet(isPresented: $editsProfile) { ParentEditor() }
    }
}
