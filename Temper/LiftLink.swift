import SwiftUI
import TemperCore

struct LiftLink: View {
    let lift: Lift
    @Binding var library: ExerciseLibrary
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)
        let layout =
            typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        NavigationLink {
            LiftScreen(lift: lift, library: $library)
        } label: {
            layout {
                Image(decorative: lift.previewName)
                    .resizable()
                    .frame(width: 54, height: 54)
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
        .listRowInsets(.vertical, 8)
    }
}
