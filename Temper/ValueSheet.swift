import SwiftUI
import TemperCore

/// Edits a draft of one value. Confirm hands it back, and swiping the sheet away discards it.
struct ValueSheet: View {
    let workoutType: WorkoutType
    let value: WorkoutValue
    let confirm: (WorkoutSettings) -> Void
    /// Fixed for the sheet's life, from the amount it opened with, so the wheel's rows don't shift as it turns.
    private let secondChoices: [Int]

    @State private var draft: WorkoutSettings

    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dismiss) private var dismiss

    init(
        workoutType: WorkoutType, value: WorkoutValue, settings: WorkoutSettings, offersEverySecond: Bool,
        confirm: @escaping (WorkoutSettings) -> Void
    ) {
        self.workoutType = workoutType
        self.value = value
        self.confirm = confirm
        secondChoices = WorkoutValue.secondChoices(everySecond: offersEverySecond, keeping: settings[value])
        _draft = State(initialValue: settings)
    }

    var body: some View {
        let ink = InkColors(contrast: contrast)
        let phase = value.phaseKind.map { PhaseColors(kind: $0, contrast: contrast) }

        VStack(spacing: 8) {
            Text(value.title)
                .font(.headline)
                .foregroundStyle(phase?.ring ?? ink.secondary)
                .padding(.top, 20)
            if showsRestLengthChoice {
                Picker("Rest length", selection: $draft.restIsOpen) {
                    Text("Duration").tag(false)
                    Text("Open").tag(true)
                }
                .pickerStyle(.segmented)
            }
            if showsRestLengthChoice && draft.restIsOpen {
                Text("until Done")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(phase?.text ?? ink.text)
                    .frame(maxHeight: .infinity)
            } else {
                wheels
                    .foregroundStyle(phase?.text ?? ink.text)
                    // A band behind the center row, so the chosen value stands out at arm's length.
                    .background {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(phase?.track ?? ink.separator)
                            .frame(height: DigitWheel.rowHeight)
                    }
                if let zeroText {
                    Text(zeroText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(phase?.ring ?? ink.secondary)
                        .lineLimit(1)
                        // Always laid out, so the wheels don't shift as the amount crosses zero.
                        .opacity(draft[value] == 0 ? 1 : 0)
                        .accessibilityHidden(draft[value] != 0)
                }
            }
            Button {
                confirm(draft)
                dismiss()
            } label: {
                Text("Confirm")
                    .font(.title2.bold())
                    .foregroundStyle(ink.onAccent)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.glassProminent)
            .tint(ink.accent)
            .padding(.bottom, 6)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityShowsLargeContentViewer()
        }
        .padding(.horizontal)
        .fontDesign(.rounded)
        .presentationDetents([.medium])
        .presentationBackground(phase?.background ?? ink.raised)
    }

    private var showsRestLengthChoice: Bool {
        value == .rest && workoutType.offersOpenRest
    }

    /// What zero means, if the value allows it: Off for Prepare, Rest and Cooldown, and until Stop for Open Rounds'
    /// Rounds.
    private var zeroText: String? {
        guard workoutType.clamped(0, as: value) == 0 else { return nil }
        return value.isTime ? "Off" : "until Stop"
    }

    @ViewBuilder private var wheels: some View {
        if value.isTime {
            HStack(spacing: 0) {
                DigitWheel(
                    values: WorkoutValue.minuteChoices,
                    selection: minutes,
                    label: "\(value.title) minutes",
                    digits: twoDigits
                )
                Text(":")
                    .font(.system(size: 54, weight: .semibold))
                    .accessibilityHidden(true)
                DigitWheel(
                    values: secondChoices,
                    selection: seconds,
                    label: "\(value.title) seconds",
                    digits: twoDigits
                )
            }
        } else {
            DigitWheel(
                values: workoutType.roundChoices,
                selection: Binding {
                    draft[value]
                } set: {
                    draft[value] = workoutType.clamped($0, as: value)
                },
                label: value.title,
                digits: value.text(for:),
                spokenValue: { $0 == WorkoutType.roundsUntilStop ? "until Stop" : "\($0)" }
            )
        }
    }

    private var minutes: Binding<Int> {
        Binding {
            draft[value] / 60
        } set: {
            draft[value] = value.amount(minutes: $0, seconds: draft[value] % 60)
        }
    }

    private var seconds: Binding<Int> {
        Binding {
            draft[value] % 60
        } set: {
            draft[value] = value.amount(minutes: draft[value] / 60, seconds: $0)
        }
    }

    private func twoDigits(_ number: Int) -> String {
        number < 10 ? "0\(number)" : "\(number)"
    }
}

extension WorkoutValue {
    /// The value's name: its Phase's, or "Rounds".
    var title: String {
        phaseKind?.name ?? "Rounds"
    }
}
