import SwiftUI
import TemperCore

struct LiftLookupSection: View {
    let lift: Lift
    let record: LiftRecord
    let save: (Double, Double?) -> Void

    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Section {
            NavigationLink {
                LookupEditor(lift: lift, record: record, save: save)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Edit Lookup")
                    Text(lift.lookupText(record, locale: locale))
                        .font(.title2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(colors.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            .accessibilityLabel("Edit Lookup")
            .accessibilityValue(lift.lookupText(record, locale: locale))
        } header: {
            Text("Training weight").foregroundStyle(colors.secondary)
        } footer: {
            let alternatives = record.alternatives
            if !alternatives.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(alternatives, id: \.weight) { alternative in
                        let weight = lift.weightText(alternative.weight, unit: record.current.unit, locale: locale)
                        let percent = alternative.percentage.formatted(
                            .number.locale(locale).precision(.significantDigits(1...5)))
                        Text("\(weight) at \(percent)%")
                    }
                }
                .monospacedDigit()
                .foregroundStyle(colors.secondary)
            }
        }
        .listRowBackground(colors.raised)
    }
}
