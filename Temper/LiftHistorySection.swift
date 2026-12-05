import SwiftUI
import TemperCore

struct LiftHistorySection: View {
    let lift: Lift
    let record: LiftRecord
    @Binding var library: ExerciseLibrary

    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Section {
            ForEach(record.history) { entry in
                NavigationLink {
                    MaxEditor(lift: lift, unit: entry.unit, correcting: entry) { weight, unit in
                        library.correctMax(entry.id, weight: weight, unit: unit, for: lift.id)
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lift.weightText(entry.weight, unit: entry.unit)).monospacedDigit()
                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(colors.secondary)
                    }
                }
                .accessibilityHint("Correct this max entry")
            }
        } header: {
            Text("Max history").foregroundStyle(colors.secondary)
        } footer: {
            Text("Tap an entry to correct its weight or unit.").foregroundStyle(colors.secondary)
        }
        .listRowBackground(colors.raised)
    }
}
