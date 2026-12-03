import Foundation

/// The settings a game is played under. Fixed when the game starts.
nonisolated struct Rules: Codable, Equatable, Sendable {
    var startingPoints = 10_000
    var multiplier = 1
    var minFan = 3
    /// Flat amount a false-win offender pays each other player. Not scaled by the multiplier.
    var falseWinPenalty = 384
}
