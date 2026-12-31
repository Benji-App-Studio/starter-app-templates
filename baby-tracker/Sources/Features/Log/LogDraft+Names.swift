/// What the pick lists tick, kept in step with the foods and medicines that carry the details: one that
/// stays picked keeps them.
extension LogDraft {
    var foodNames: [String] {
        get { foods.map(\.name) }
        set {
            foods.removeAll { !newValue.contains($0.name) }
            for name in newValue where !foods.contains(where: { $0.name == name }) {
                foods.append(FoodLog(name: name, category: FoodsConfig.all.first { $0.name == name }?.category ?? "Food"))
            }
        }
    }

    var medicineNames: [String] {
        get { medications.map(\.name) }
        set {
            medications.removeAll { !newValue.contains($0.name) }
            for name in newValue where !medications.contains(where: { $0.name == name }) {
                medications.append(MedicationDose(name: name, dose: ""))
            }
        }
    }
}
