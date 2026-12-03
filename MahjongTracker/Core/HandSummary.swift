import Foundation

nonisolated extension ReplayedHand {
    /// One-line description for the history list, such as "Amy wins 5 fan off Ben (+48)".
    func summary(names: PerSeat<String>) -> String {
        let honbaSuffix = round.honba > 0 ? " +\(round.honba)本" : ""
        switch hand {
        case .selfDraw(let winner, let fan):
            return "\(names[winner]) tsumo \(Self.fanText(fan))\(honbaSuffix) (\(deltas[winner].signed))"
        case .discard(let winner, let discarder, let fan):
            return "\(names[winner]) wins \(Self.fanText(fan)) off \(names[discarder])\(honbaSuffix) (\(deltas[winner].signed))"
        case .falseWin(let offender):
            return "\(names[offender]) false win (\(deltas[offender].signed))"
        case .drawOut:
            return "Draw out — no winner"
        case .adjustment(let seat, let amount, let note):
            return "\(names[seat]): \(amount.signed) (\(note.isEmpty ? "Manual adjustment" : note))"
        }
    }

    private static func fanText(_ fan: Int) -> String {
        fan >= ScoringEngine.limitFan ? "Limit" : "\(fan) fan"
    }
}

nonisolated extension Int {
    /// The number with a + in front when positive, such as +48 or -16.
    var signed: String { self > 0 ? "+\(self)" : "\(self)" }
}
