import SwiftUI
import TemperCore

struct MaxEditor: View {
    let lift: Lift
    let entry: MaxEntry
    let save: (Double, WeightUnit) -> Void

    @State private var weight: LiftNumberInput
    @State private var unit: WeightUnit
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorSchemeContrast) private var contrast

    init(lift: Lift, entry: MaxEntry, save: @escaping (Double, WeightUnit) -> Void) {
        self.lift = lift
        self.entry = entry
        self.save = save
        _weight = State(initialValue: .number(entry.weight))
        _unit = State(initialValue: entry.unit)
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Form {
            MaxFields(lift: lift, weight: $weight, unit: $unit, correcting: entry)
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(colors.text)
        .background(colors.background)
        .navigationTitle("Correct Max")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save Correction", systemImage: "checkmark", role: .confirm) {
                    if let value = weight.value {
                        save(value, unit)
                        dismiss()
                    }
                }
                .disabled(weight.value == nil || (weight.value == entry.weight && unit == entry.unit))
            }
        }
    }
}
