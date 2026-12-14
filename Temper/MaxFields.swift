import SwiftUI
import TemperCore

struct MaxFields: View {
    let lift: Lift
    @Binding var weight: LiftNumberInput
    @Binding var unit: WeightUnit
    var correcting: MaxEntry?

    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Section {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    weightField
                    unitPicker.frame(width: 112)
                }
                VStack(alignment: .leading) {
                    weightField
                    unitPicker
                }
            }
        } header: {
            Text("Reference max (\(lift.load.rawValue))").foregroundStyle(colors.secondary)
        } footer: {
            if case .invalid = weight {
                Text("Enter a weight greater than zero.").foregroundStyle(colors.secondary)
            } else if let correcting {
                Text("Recorded \(correcting.date, format: .dateTime.year().month().day().hour().minute())")
                    .monospacedDigit()
                    .foregroundStyle(colors.secondary)
            }
        }
        .listRowBackground(colors.raised)
    }

    private var weightField: some View {
        TextField(
            "Reference max", value: $weight, format: LiftNumberFormat(locale: locale),
            prompt: Text("Enter weight").foregroundStyle(InkColors(contrast: contrast).secondary)
        )
        .accessibilityLabel("Reference max (\(unit.rawValue) \(lift.load.rawValue))")
        .keyboardType(.decimalPad)
        .font(.title2.weight(.semibold).monospacedDigit())
        .frame(minHeight: 44)
    }

    private var unitPicker: some View {
        Picker("Unit", selection: $unit) {
            ForEach(WeightUnit.allCases, id: \.self) { choice in
                Text(choice.rawValue).tag(choice)
            }
        }
        .pickerStyle(.segmented)
    }
}
