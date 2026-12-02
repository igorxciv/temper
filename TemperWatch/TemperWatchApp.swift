import HealthKit
import SwiftUI
import TemperCore
import WatchKit

/// The Watch app: a companion to the iPhone app, which carries it onto the Watch. Every Workout starts on the iPhone,
/// which opens the Watch at Start, and the Watch follows it.
@main
struct TemperWatchApp: App {
    @WKApplicationDelegateAdaptor private var delegate: WatchAppDelegate

    var body: some Scene {
        WindowGroup {
            WatchRootView(session: .shared)
        }
    }
}

/// Receives the iPhone's request to open the Watch for a Workout, and the system's after a crash during one.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {
    func applicationDidFinishLaunching() {
        WatchPreferencesStore.shared.activate()
    }

    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        WatchSession.shared.handle(workoutConfiguration)
    }

    func handleActiveWorkoutRecovery() {
        WatchSession.shared.recover()
    }
}

/// Shows the screen the session's flow is on.
struct WatchRootView: View {
    let session: WatchSession
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        screen
            .onChange(of: scenePhase) { _, phase in
                if phase == .background {
                    session.backgrounded()
                }
            }
    }

    @ViewBuilder private var screen: some View {
        switch session.screen {
        case .idle:
            IdleScreen()
        case .waiting:
            WaitingScreen(end: session.end)
        case .running(let phase, let isConnected):
            WatchRunningPages(
                phase: phase, isConnected: isConnected, heartRate: session.heartRate, tap: session.tap,
                end: session.end)
        case .complete(let completion):
            WatchCompleteScreen(
                completion: completion, heartRate: session.heartRate.current.summary, done: session.done)
        case .updateNeeded:
            UpdateNeededScreen()
        case .otherWorkout:
            IdleNotice(idle: .otherWorkoutRunning)
        }
    }
}
