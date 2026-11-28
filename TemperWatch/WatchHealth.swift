import Foundation
import HealthKit
import OSLog
import TemperCore

/// What the Watch reads of its Health permission. It never asks: the iPhone's Settings asks once, and the Watch shares
/// that grant. The Watch keeps both usage strings only in case a later watchOS separates the grants.
enum WatchHealth {
    private static let store = HKHealthStore()

    /// Whether the Watch may run its workout session. Temper saves no workouts, but Apple's guide asks for workout
    /// sharing for any session, so that grant stands for the session's. The iPhone opens the Watch at Start only when
    /// this holds on the iPhone.
    static var workoutsAllowed: Bool {
        HKHealthStore.isHealthDataAvailable() && store.authorizationStatus(for: .workoutType()) == .sharingAuthorized
    }

    /// What the Zones are worked out from: the date of birth and the newest resting heart rate, however old. Health
    /// returns nothing for a read that isn't allowed, so a missing value and a denied one look the same.
    struct ZoneInputs: Sendable {
        let dateOfBirth: DateComponents?
        let restingHeartRate: Double?

        /// `nil` without either input, which hides the Zone meter for the Workout.
        func zones(start: Date) -> Zones? {
            guard let dateOfBirth, let restingHeartRate else { return nil }
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = .current
            return Zones(dateOfBirth: dateOfBirth, restingHeartRate: restingHeartRate, start: start, calendar: calendar)
        }
    }

    static func zoneInputs() async -> ZoneInputs {
        let dateOfBirth = try? store.dateOfBirthComponents()
        let newest = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(.restingHeartRate))],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)], limit: 1)
        let resting = try? await newest.result(for: store).first?.quantity.doubleValue(for: .beatsPerMinute)
        return ZoneInputs(dateOfBirth: dateOfBirth, restingHeartRate: resting)
    }

    /// The number of heart-rate readings taken at or after `start`, for ``OtherWorkout``. A read that isn't allowed or
    /// fails counts none, so the Watch starts its session as it would without the check.
    ///
    /// A workout saves heart rate as series: one sample holds many readings and can span minutes, starting before
    /// `start`. So the count goes through every reading of each sample that overlaps the window, not the samples.
    static func heartRateReadings(since start: Date) async -> Int {
        let readings = HKQuantitySeriesSampleQueryDescriptor(
            predicate: .quantitySample(
                type: HKQuantityType(.heartRate),
                predicate: HKQuery.predicateForSamples(withStart: start, end: nil)))
        var count = 0
        do {
            for try await reading in readings.results(for: store) where reading.dateInterval.start >= start {
                count += 1
            }
        } catch {
            // What was counted before the failure still counts.
            log.error("Heart-rate readings failed: \(error.localizedDescription, privacy: .public)")
        }
        // The pace has only been reasoned out, so this shows on the devices what the check saw.
        log.info("Heart-rate readings since \(start, privacy: .public): \(count, privacy: .public)")
        return count
    }

    private static let log = Logger(subsystem: "Temper", category: "OtherWorkout")
}

extension HKUnit {
    nonisolated static var beatsPerMinute: HKUnit { .count().unitDivided(by: .minute()) }
}
