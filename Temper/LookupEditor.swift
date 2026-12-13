import SwiftUI
import TemperCore

struct LookupEditor: View {
    let lift: Lift
    let record: LiftRecord
    let save: (Double, Double?) -> Void

    @State private var percentage: LiftNumberInput
    @State private var increment: LiftNumberInput
    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dismiss) private var dismiss

    init(lift: Lift, record: LiftRecord, save: @escaping (Double, Double?) -> Void) {
        self.lift = lift
        self.record = record
        self.save = save
        _percentage = State(initialValue: .number(record.percentage))
        _increment = State(initialValue: record.increment.map(LiftNumberInput.number) ?? .empty)
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let format = LiftNumberFormat(locale: locale)
        Form {
            Section {
                TextField(
                    "Percentage", value: $percentage, format: format,
                    prompt: Text("Percentage").foregroundStyle(colors.secondary)
                )
                .accessibilityLabel("Percentage of reference max")
                .keyboardType(.decimalPad)
                .monospacedDigit()
            } header: {
                Text("Percentage of reference max").foregroundStyle(colors.secondary)
            }
            .listRowBackground(colors.raised)

            Section {
                TextField(
                    "Equipment increment", value: $increment, format: format,
                    prompt: Text("Optional").foregroundStyle(colors.secondary)
                )
                .accessibilityLabel("Equipment increment (\(record.current.unit.rawValue) \(lift.load.rawValue))")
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
                    if let percent = percentage.value {
                        save(percent, increment.value)
                        dismiss()
                    }
                }
                .disabled(percentage.value == nil || (increment != .empty && increment.value == nil))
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
