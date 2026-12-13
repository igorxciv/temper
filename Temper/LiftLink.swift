import SwiftUI
import TemperCore

struct LiftLink: View {
    let lift: Lift
    @Binding var library: ExerciseLibrary
    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        NavigationLink {
            LiftScreen(lift: lift, library: $library)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(lift.displayName).foregroundStyle(colors.text)
                if let record = library.record(for: lift.id) {
                    Text(lift.lookupText(record, locale: locale))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(colors.secondary)
                }
            }
        }
    }
}
