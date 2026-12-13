import SwiftUI
import TemperCore

struct CustomLiftSheet: View {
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
                    TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(colors.secondary))
                        .accessibilityLabel("Exercise name")
                    TextField(
                        "Equipment (optional)", text: $equipment,
                        prompt: Text("Equipment (optional)").foregroundStyle(colors.secondary)
                    )
                    .accessibilityLabel("Equipment (optional)")
                    Picker("Weight is", selection: $load) {
                        ForEach(LoadBasis.allCases, id: \.self) { basis in
                            Text(basis.rawValue).tag(basis)
                        }
                    }
                }
                .listRowBackground(colors.raised)
            }
            .scrollContentBackground(.hidden)
            .foregroundStyle(colors.text)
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
