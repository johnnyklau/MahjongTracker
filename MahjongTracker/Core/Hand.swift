import Foundation

/// What happened in one hand. A game is the list of these; every score,
/// dealer and round is worked out by replaying them (see `GameRecord.replay`).
nonisolated enum Hand: Codable, Equatable, Sendable {
    /// The winner drew the winning tile themselves (tsumo). All three others pay.
    case selfDraw(winner: Seat, fan: Int)
    /// The winner claimed `discarder`'s tile. The discarder alone pays.
    case discard(winner: Seat, discarder: Seat, fan: Int)
    /// `offender` declared an invalid win (詐糊) and pays the flat penalty to each other player.
    case falseWin(offender: Seat)
    /// The wall ran out with no winner.
    case drawOut
    /// A manual correction to one player's points. Does not end the hand.
    case adjustment(seat: Seat, amount: Int, note: String)

    /// The winning seat, for the two kinds of win.
    var winner: Seat? {
        switch self {
        case .selfDraw(let winner, _), .discard(let winner, _, _): winner
        case .falseWin, .drawOut, .adjustment: nil
        }
    }
}

/// A hand as it sits in the game log.
nonisolated struct RecordedHand: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var recordedAt = Date()
    var hand: Hand
}
