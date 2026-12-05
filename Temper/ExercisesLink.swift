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
