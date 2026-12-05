import SwiftUI
import TemperCore

struct LiftLink: View {
    let lift: Lift
    let recent: LiftRecord?
    @Binding var library: ExerciseLibrary
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        NavigationLink {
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
