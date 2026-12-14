import SwiftUI
import TemperCore

struct LiftScreen: View {
    let lift: Lift
    @Binding var library: ExerciseLibrary

    @State private var draft: LiftDraft
    @State private var clearing = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorSchemeContrast) private var contrast

    init(lift: Lift, library: Binding<ExerciseLibrary>) {
        self.lift = lift
        _library = library
        let saved = library.wrappedValue
        _draft = State(initialValue: LiftDraft(record: saved.record(for: lift.id), lastUnit: saved.lastUnit))
    }

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let record = library.record(for: lift.id)
        Form {
            MaxFields(lift: lift, weight: $draft.weight, unit: $draft.unit)
            LiftLookupSection(lift: lift, draft: $draft)

            if let record {
                LiftHistorySection(lift: lift, record: record, library: $library)

                Section {
                    Button("Clear Record", role: .destructive) { clearing = true }
                        .confirmationDialog(
                            "Clear the record for \(lift.displayName)?", isPresented: $clearing,
                            titleVisibility: .visible
                        ) {
                            Button("Clear Record", role: .destructive) {
                                library.clearRecord(for: lift.id)
                                draft = LiftDraft(record: nil, lastUnit: library.lastUnit)
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This clears the saved max history and lookup settings.")
                        }
                }
                .listRowBackground(colors.raised)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollContentBackground(.hidden)
        .foregroundStyle(colors.text)
        .background(colors.background)
        .navigationTitle(lift.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", systemImage: "checkmark", role: .confirm) {
                    draft.save(to: &library, for: lift.id)
                    dismiss()
                }
                .disabled(!draft.isValid || draft == LiftDraft(record: record, lastUnit: library.lastUnit))
            }
        }
        .onChange(of: record?.current) { _, current in
            if let current {
                draft.weight = .number(current.weight)
                draft.unit = current.unit
            }
        }
        .onAppear { library.select(lift.id) }
    }
}
