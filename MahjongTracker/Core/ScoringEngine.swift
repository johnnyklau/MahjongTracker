import Foundation

nonisolated enum ScoringEngine {

    // Fan-to-points table from HK Mahjong scoring guide.
    // Doubles up to 4 fan, then every 2 fan doubles from that point.
    // Index = fan count; index 13 = limit hand (384).
    static let fanPointsTable: [Int] = [
        1,   // 0 fan
        2,   // 1 fan
        4,   // 2 fan
        8,   // 3 fan
        16,  // 4 fan
        24,  // 5 fan
        32,  // 6 fan
        48,  // 7 fan
        64,  // 8 fan
        96,  // 9 fan
        128, // 10 fan
        192, // 11 fan
        256, // 12 fan
        384  // 13+ fan (limit)
    ]

    static let limitFan = 13
    static let limitPoints = 384

    static func points(for fan: Int) -> Int {
        if fan >= limitFan { return limitPoints }
        if fan < 0 { return fanPointsTable[0] }
        return fanPointsTable[fan]
    }

    /// What `hand` pays each seat, given the honba count it was played at.
    /// Each honba adds 100 to every payment.
    static func deltas(for hand: Hand, honba: Int, rules: Rules) -> PerSeat<Int> {
        let bonus = honba * 100
        switch hand {
        case .selfDraw(let winner, let fan):
            // Each of the three others pays the base.
            let each = points(for: fan) * rules.multiplier + bonus
            return PerSeat { $0 == winner ? each * 3 : -each }
        case .discard(let winner, let discarder, let fan):
            // 全銃: the discarder alone pays double the base.
            let amount = points(for: fan) * rules.multiplier * 2 + bonus
            return PerSeat { $0 == winner ? amount : $0 == discarder ? -amount : 0 }
        case .falseWin(let offender):
            let penalty = rules.falseWinPenalty
            return PerSeat { $0 == offender ? -penalty * 3 : penalty }
        case .drawOut:
            return PerSeat(repeating: 0)
        case .adjustment(let seat, let amount, _):
            return PerSeat { $0 == seat ? amount : 0 }
        }
    }
}
