import SwiftUI
import TemperCore

struct MaxEditor: View {
    let lift: Lift
    let unit: WeightUnit
    var correcting: MaxEntry?
    let save: (Double, WeightUnit) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Form {
            MaxFields(lift: lift, unit: unit, correcting: correcting) { weight, unit in
                save(weight, unit)
                dismiss()
            }
        }
        .scrollContentBackground(.hidden)
        .background(InkColors(contrast: contrast).background)
        .navigationTitle(correcting == nil ? "Update Max" : "Correct Max")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MaxFields: View {
    let lift: Lift
    let correcting: MaxEntry?
    let save: (Double, WeightUnit) -> Void

    @State private var weight: String
    @State private var unit: WeightUnit
    @Environment(\.colorSchemeContrast) private var contrast

    init(lift: Lift, unit: WeightUnit, correcting: MaxEntry? = nil, save: @escaping (Double, WeightUnit) -> Void) {
        self.lift = lift
        self.correcting = correcting
        self.save = save
        _unit = State(initialValue: unit)
        _weight = State(initialValue: correcting.map { inputText($0.weight) } ?? "")
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let value = positiveNumber(weight)
        Section {
            TextField("Reference max", text: $weight, prompt: Text("Enter weight"))
                .keyboardType(.decimalPad)
                .monospacedDigit()
            if correcting == nil {
                Picker("Unit", selection: $unit) {
                    ForEach(WeightUnit.allCases, id: \.self) { choice in
                        Text("\(choice.rawValue) \(lift.load.rawValue)").tag(choice)
                    }
                }
            } else {
                LabeledContent("Unit", value: "\(unit.rawValue) \(lift.load.rawValue)")
            }
        } header: {
            Text("Reference max")
        } footer: {
            if let correcting {
                Text("Correct the weight recorded \(correcting.date.formatted(date: .abbreviated, time: .shortened)).")
            } else {
                Text("Use the weight you count as 100% for this exercise.")
            }
        }
        .listRowBackground(colors.raised)

        Section {
            Button(correcting == nil ? "Save Max" : "Save Correction") {
                if let value { save(value, unit) }
            }
            .disabled(value == nil)
        }
        .listRowBackground(colors.raised)
    }
}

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
        _percentage = State(initialValue: inputText(record.percentage))
        _increment = State(initialValue: record.increment.map(inputText) ?? "")
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let percent = positiveNumber(percentage)
        let step = positiveNumber(increment)
        Form {
            Section("Percentage of reference max") {
                TextField("Percentage", text: $percentage)
                    .keyboardType(.decimalPad)
                    .monospacedDigit()
            }
            .listRowBackground(colors.raised)

            Section {
                TextField("Equipment increment", text: $increment, prompt: Text("Optional"))
                    .keyboardType(.decimalPad)
                    .monospacedDigit()
            } header: {
                Text("Equipment increment (\(record.current.unit.rawValue) \(lift.load.rawValue))")
            } footer: {
                Text("Enter the step between available weights to see the options on either side of your target.")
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
        .background(colors.background)
        .navigationTitle("Edit Lookup")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private func inputText(_ value: Double) -> String {
    value.formatted(.number.grouping(.never).precision(.significantDigits(1...15)))
}

private func positiveNumber(_ text: String) -> Double? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let format = FloatingPointFormatStyle<Double>.number.grouping(.never)
    guard let number = trimmed.wholeMatch(of: format)?.output, number.isFinite, number > 0 else { return nil }
    return number
}
