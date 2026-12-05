import SwiftUI
import TemperCore

struct ExercisesLink: View {
    @Bindable var remembered: RememberedValues

    var body: some View {
        NavigationLink {
            ExercisesScreen(library: $remembered.exercises)
        } label: {
            Label("Exercises", systemImage: "dumbbell")
        }
    }
}

private struct ExercisesScreen: View {
    @Binding var library: ExerciseLibrary

    @State private var query = ""
    @State private var selected: Lift?
    @State private var addingCustom = false
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let matches = library.lifts(matching: query)
        List {
            if query.isEmpty && !library.recent.isEmpty {
                Section("Recent") {
                    ForEach(library.recent) { lift in
                        liftRow(lift, recent: library.record(for: lift.id))
                    }
                }
                .listRowBackground(colors.raised)
            }
            ForEach(MuscleGroup.allCases, id: \.self) { group in
                let lifts = matches.filter { $0.group == group }
                if !lifts.isEmpty {
                    Section(group.rawValue) {
                        ForEach(lifts) { lift in
                            liftRow(lift, recent: nil)
                        }
                    }
                    .listRowBackground(colors.raised)
                }
            }
        }
        .overlay {
            if matches.isEmpty {
                ContentUnavailableView.search(text: query)
            }
        }
        .scrollContentBackground(.hidden)
        .background(colors.background)
        .searchable(text: $query, prompt: "Search exercises")
        .navigationTitle("Exercises")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Custom Exercise", systemImage: "plus") { addingCustom = true }
            }
        }
        .sheet(isPresented: $addingCustom) {
            CustomLiftSheet { name, equipment, load in
                if let lift = library.addCustom(named: name, equipment: equipment, load: load) {
                    addingCustom = false
                    selected = lift
                }
            }
        }
        .navigationDestination(item: $selected) { lift in
            LiftScreen(lift: lift, library: $library)
        }
    }

    private func liftRow(_ lift: Lift, recent: LiftRecord?) -> some View {
        let colors = InkColors(contrast: contrast)
        return NavigationLink {
            LiftScreen(lift: lift, library: $library)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(lift.name).foregroundStyle(colors.text)
                if let recent {
                    Text(lift.lookupText(recent))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(colors.secondary)
                } else if !lift.equipment.isEmpty {
                    Text(lift.equipment)
                        .font(.subheadline)
                        .foregroundStyle(colors.secondary)
                }
            }
        }
    }
}

private struct CustomLiftSheet: View {
    let add: (String, String, LoadBasis) -> Void

    @State private var name = ""
    @State private var equipment = ""
    @State private var load = LoadBasis.total
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    TextField("Equipment (optional)", text: $equipment)
                    Picker("Weight is", selection: $load) {
                        ForEach(LoadBasis.allCases, id: \.self) { basis in
                            Text(basis.rawValue).tag(basis)
                        }
                    }
                }
                .listRowBackground(colors.raised)
            }
            .scrollContentBackground(.hidden)
            .background(colors.background)
            .navigationTitle("Custom Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", role: .confirm) { add(name, equipment, load) }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
