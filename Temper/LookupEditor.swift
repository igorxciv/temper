import SwiftUI
import TemperCore

struct LookupEditor: View {
    let lift: Lift
    let record: LiftRecord
    let save: (Double, Double?) -> Void

    @State private var percentage: String
    @State private var increment: String
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dismiss) private var dismiss

    init(lift: Lift, record: LiftRecord, save: @escaping (Double, Double?) -> Void) {
        self.lift = lift
        self.record = record
        self.save = save
        _percentage = State(initialValue: formattedLiftNumber(record.percentage))
        _increment = State(initialValue: record.increment.map(formattedLiftNumber) ?? "")
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let percent = positiveLiftNumber(percentage)
        let step = positiveLiftNumber(increment)
        Form {
            Section {
                TextField("Percentage", text: $percentage)
                    .keyboardType(.decimalPad)
                    .monospacedDigit()
            } header: {
                Text("Percentage of reference max").foregroundStyle(colors.secondary)
            }
            .listRowBackground(colors.raised)

            Section {
                TextField(
                    "Equipment increment", text: $increment, prompt: Text("Optional").foregroundStyle(colors.secondary)
                )
                .keyboardType(.decimalPad)
                .monospacedDigit()
            } header: {
                Text("Equipment increment (\(record.current.unit.rawValue) \(lift.load.rawValue))")
                    .foregroundStyle(colors.secondary)
            } footer: {
                Text("Enter the step between available weights to see the options on either side of your target.")
                    .foregroundStyle(colors.secondary)
            }
            .listRowBackground(colors.raised)

            Section {
                Button("Save Lookup") {
                    if let percent {
                        save(percent, step)
                        dismiss()
                    }
                }
                .disabled(percent == nil || (!increment.isEmpty && step == nil))
            }
            .listRowBackground(colors.raised)
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(colors.text)
        .background(colors.background)
        .navigationTitle("Edit Lookup")
        .navigationBarTitleDisplayMode(.inline)
    }
}
