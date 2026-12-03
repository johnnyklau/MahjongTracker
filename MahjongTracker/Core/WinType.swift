import Foundation

nonisolated enum WinType: String, Codable {
    case tsumo
    case dealIn
    case manual
    case foulHand  // false win — offender identified by winnerSeatIndex
    case drawOut   // no winner — all deltas zero, dealer stays, honba increments
}
