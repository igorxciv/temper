import SwiftUI
import TemperCore

struct ExercisesLink: View {
    @Bindable var remembered: RememberedValues

    var body: some View {
        NavigationLink {
            ExercisesScreen(library: $remembered.exercises)
                .alert("Couldn’t Save Exercises", isPresented: $remembered.exerciseSaveFailed) {
                } message: {
                    Text("Your latest changes may be lost when you close Temper.")
                }
        } label: {
            Label("Exercises", systemImage: "dumbbell")
        }
    }
}
