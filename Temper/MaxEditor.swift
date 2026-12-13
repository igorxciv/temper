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
        let colors = InkColors(contrast: contrast)
        Form {
            MaxFields(lift: lift, unit: unit, correcting: correcting) { weight, unit in
                save(weight, unit)
                dismiss()
            }
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(colors.text)
        .background(colors.background)
        .navigationTitle(correcting == nil ? "Update Max" : "Correct Max")
        .navigationBarTitleDisplayMode(.inline)
    }
}
