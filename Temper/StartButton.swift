import SwiftUI
import TemperCore

/// Start, in amber at the foot of setup and Describe. With an estimate it says "Start · 08:50".
struct StartButton: View {
    let estimate: Duration?
    let start: () -> Void

    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let colors = InkColors(contrast: contrast)

        Button(action: start) {
            Text(title)
                .font(.title2.bold().monospacedDigit())
                .foregroundStyle(colors.onAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.glassProminent)
        .tint(colors.accent)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityShowsLargeContentViewer()
    }

    private var title: String {
        guard let estimate else { return "Start" }
        return "Start · \(estimate.clockText)"
    }
}
