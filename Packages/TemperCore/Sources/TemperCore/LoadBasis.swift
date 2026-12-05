import Foundation

public nonisolated enum LoadBasis: String, CaseIterable, Codable, Sendable {
    case perHand = "per hand"
    case total
}
