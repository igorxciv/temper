import SwiftUI
import TemperCore

struct LiftScreen: View {
    let lift: Lift
    @Binding var library: ExerciseLibrary

    @State private var clearing = false
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        Form {
            if let record = library.record(for: lift.id) {
                Section {
                    Text(lift.lookupText(record))
                        .font(.title2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(colors.text)
                    ForEach(record.alternatives, id: \.weight) { alternative in
                        let weight = lift.weightText(alternative.weight, unit: record.current.unit)
                        let percent = alternative.percentage.formatted(.number.precision(.significantDigits(1...5)))
                        Text("\(weight) at \(percent)%")
                            .monospacedDigit()
                            .foregroundStyle(colors.secondary)
                    }
                    NavigationLink("Edit Lookup") {
                        LookupEditor(lift: lift, record: record) { percentage, increment in
                            library.setLookup(percentage: percentage, increment: increment, for: lift.id)
                        }
                    }
                } header: {
                    Text("Training weight")
                }
                .listRowBackground(colors.raised)

                Section {
                    Text(lift.weightText(record.current.weight, unit: record.current.unit))
                        .monospacedDigit()
                    NavigationLink("Update Max") {
                        MaxEditor(lift: lift, unit: record.current.unit) { weight, unit in
                            library.saveMax(weight, unit: unit, for: lift.id)
                        }
                    }
                } header: {
                    Text("Reference max")
                }
                .listRowBackground(colors.raised)

                Section {
                    ForEach(record.history, id: \.id) { entry in
                        NavigationLink {
                            MaxEditor(lift: lift, unit: entry.unit, correcting: entry) { weight, _ in
                                library.correctMax(entry.id, weight: weight, for: lift.id)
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
                    Text("Max history")
                } footer: {
                    Text("Tap an entry to correct its weight.")
                }
                .listRowBackground(colors.raised)

                Section {
                    Button("Clear Record", role: .destructive) { clearing = true }
                }
                .listRowBackground(colors.raised)
            } else {
                MaxFields(lift: lift, unit: library.lastUnit) { weight, unit in
                    library.saveMax(weight, unit: unit, for: lift.id)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(colors.background)
        .navigationTitle(lift.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { library.select(lift.id) }
        .confirmationDialog("Clear the record for \(lift.name)?", isPresented: $clearing, titleVisibility: .visible) {
            Button("Clear Record", role: .destructive) { library.clearRecord(for: lift.id) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears the saved max history and lookup settings.")
        }
    }
}

extension Lift {
    func weightText(_ weight: Double, unit: WeightUnit) -> String {
        let value = weight.formatted(.number.precision(.significantDigits(1...15)))
        return String(localized: "\(value) \(unit.rawValue) \(load.rawValue)")
    }

    func lookupText(_ record: LiftRecord) -> String {
        let percent = record.percentage.formatted(.number.precision(.significantDigits(1...15)))
        let weight = weightText(record.exactWeight, unit: record.current.unit)
        return String(localized: "\(percent)% · \(weight)")
    }
}
