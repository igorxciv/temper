import SwiftUI
import TemperCore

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
        _weight = State(initialValue: correcting.map { formattedLiftNumber($0.weight) } ?? "")
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let value = positiveLiftNumber(weight)
        Section {
            TextField("Reference max", text: $weight, prompt: Text("Enter weight").foregroundStyle(colors.secondary))
                .keyboardType(.decimalPad)
                .monospacedDigit()
            Picker("Unit", selection: $unit) {
                ForEach(WeightUnit.allCases, id: \.self) { choice in
                    Text("\(choice.rawValue) \(lift.load.rawValue)").tag(choice)
                }
            }
        } header: {
            Text("Reference max").foregroundStyle(colors.secondary)
        } footer: {
            if let correcting {
                Text("Correct the max recorded \(correcting.date.formatted(date: .abbreviated, time: .shortened)).")
                    .monospacedDigit()
                    .foregroundStyle(colors.secondary)
            } else {
                Text("Use the weight you count as 100% for this exercise.")
                    .monospacedDigit()
                    .foregroundStyle(colors.secondary)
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
