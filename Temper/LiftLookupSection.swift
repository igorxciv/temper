import SwiftUI
import TemperCore

struct LiftLookupSection: View {
    let lift: Lift
    @Binding var draft: LiftDraft

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let target = draft.target
        let weight = target.map { lift.weightText($0.exactWeight, unit: draft.unit, locale: locale) }
        Section {
            VStack(spacing: 8) {
                Text(weight ?? "– \(draft.unit.rawValue) \(lift.load.rawValue)")
                    .font(.largeTitle.weight(.semibold).monospacedDigit())
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.65)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(weight == nil ? colors.secondary : colors.text)
                    .accessibilityLabel("Training weight")
                    .accessibilityValue(weight ?? "Not set")
                percentageControl
                Slider(value: $draft.sliderValue, in: 1...100, step: 1) {
                    Text("Percentage of reference max")
                }
                .accessibilityValue("\(format.format(draft.percentage))%, \(weight ?? "")")
            }
            .padding(.vertical, 4)
        } header: {
            Text("Training weight").foregroundStyle(colors.secondary)
        } footer: {
            if draft.percentage.value == nil {
                Text("Enter a percentage greater than zero.").foregroundStyle(colors.secondary)
            }
        }
        .listRowBackground(colors.raised)

        Section {
            TextField(
                "Equipment increment", value: $draft.increment, format: format,
                prompt: Text("Optional").foregroundStyle(colors.secondary)
            )
            .accessibilityLabel("Equipment increment (\(draft.unit.rawValue) \(lift.load.rawValue))")
            .keyboardType(.decimalPad)
            .monospacedDigit()
        } header: {
            Text("Equipment increment (\(draft.unit.rawValue))").foregroundStyle(colors.secondary)
        } footer: {
            let alternatives = target?.alternatives ?? []
            if case .invalid = draft.increment {
                Text("Enter a positive increment or leave it blank.").foregroundStyle(colors.secondary)
            } else if draft.increment == .empty {
                Text("Enter the step between weights to see the nearest available loads.")
                    .foregroundStyle(colors.secondary)
            } else if !alternatives.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(alternatives, id: \.weight) { alternative in
                        let load = lift.weightText(alternative.weight, unit: draft.unit, locale: locale)
                        let percent = alternative.percentage.formatted(
                            .number.locale(locale).precision(.significantDigits(1...5)))
                        Text("\(load) at \(percent)%")
                    }
                }
                .monospacedDigit()
                .foregroundStyle(colors.secondary)
            }
        }
        .listRowBackground(colors.raised)
    }

    private var format: LiftNumberFormat { LiftNumberFormat(locale: locale) }

    private var percentageControl: some View {
        HStack(spacing: 16) {
            HStack(spacing: 2) {
                TextField("Percentage", value: $draft.percentage, format: format, prompt: Text("–"))
                    .accessibilityLabel("Percentage of reference max")
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(minHeight: 44)
                Text("%").accessibilityHidden(true)
                if !typeSize.isAccessibilitySize {
                    Text("of max")
                        .font(.body)
                        .foregroundStyle(InkColors(contrast: contrast).secondary)
                        .padding(.leading, 4)
                        .accessibilityHidden(true)
                }
            }
            .font(.title2.weight(.semibold).monospacedDigit())
            Stepper("Percentage", value: $draft.sliderValue, in: 1...100)
                .labelsHidden()
        }
    }
}
