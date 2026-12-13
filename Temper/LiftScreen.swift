import SwiftUI
import TemperCore

struct LiftScreen: View {
    let lift: Lift
    @Binding var library: ExerciseLibrary

    @State private var clearing = false
    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Form {
            if let record = library.record(for: lift.id) {
                LiftLookupSection(lift: lift, record: record) { percentage, increment in
                    library.setLookup(percentage: percentage, increment: increment, for: lift.id)
                }

                Section {
                    NavigationLink {
                        MaxEditor(lift: lift, unit: record.current.unit) { weight, unit in
                            library.saveMax(weight, unit: unit, for: lift.id)
                        }
                    } label: {
                        LabeledContent {
                            Text(lift.weightText(record.current.weight, unit: record.current.unit, locale: locale))
                                .monospacedDigit()
                                .foregroundStyle(colors.secondary)
                        } label: {
                            Text("Update Max")
                        }
                    }
                } header: {
                    Text("Reference max").foregroundStyle(colors.secondary)
                }
                .listRowBackground(colors.raised)

                LiftHistorySection(lift: lift, record: record, library: $library)

                Section {
                    Button("Clear Record", role: .destructive) { clearing = true }
                        .confirmationDialog(
                            "Clear the record for \(lift.displayName)?", isPresented: $clearing,
                            titleVisibility: .visible
                        ) {
                            Button("Clear Record", role: .destructive) { library.clearRecord(for: lift.id) }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This clears the saved max history and lookup settings.")
                        }
                }
                .listRowBackground(colors.raised)
            } else {
                MaxFields(lift: lift, unit: library.lastUnit) { weight, unit in
                    library.saveMax(weight, unit: unit, for: lift.id)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .foregroundStyle(colors.text)
        .background(colors.background)
        .navigationTitle(lift.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { library.select(lift.id) }
    }
}
