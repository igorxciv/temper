import SwiftUI
import TemperCore

struct ExercisesScreen: View {
    @Binding var library: ExerciseLibrary

    @State private var query = ""
    @State private var selected: Lift?
    @State private var addingCustom = false
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let matches = Dictionary(grouping: library.lifts(matching: query), by: \.group)
        let groups = MuscleGroup.allCases.filter { matches[$0] != nil }
        let recent = query.allSatisfy(\.isWhitespace) ? library.recent : []
        List {
            if !recent.isEmpty {
                Section {
                    ForEach(recent) { lift in
                        LiftLink(lift: lift, library: $library)
                    }
                } header: {
                    Text("Recent").foregroundStyle(colors.secondary)
                }
                .listRowBackground(colors.raised)
            }
            ForEach(groups, id: \.self) { group in
                Section {
                    ForEach(matches[group, default: []]) { lift in
                        LiftLink(lift: lift, library: $library)
                    }
                } header: {
                    Text(group.rawValue).foregroundStyle(colors.secondary)
                }
                .listRowBackground(colors.raised)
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
}
