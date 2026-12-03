import Foundation

/// Who sits in a seat. A snapshot taken when the game starts, so editing or
/// deleting a profile later never changes a past game.
nonisolated struct SeatAssignment: Codable, Equatable, Sendable {
    var profileID: UUID?
    var name: String
    var emoji = ""
    var colorHex = ""
}

nonisolated extension SeatAssignment {
    /// Colors given to guests (players without a profile).
    static let guestPalette = ["#E74C3C", "#3498DB", "#2ECC71", "#F39C12"]

    /// Gives each guest the next palette color that no profile player is using.
    /// Profile players keep their own color.
    static func coloringGuests(_ players: [SeatAssignment]) -> [SeatAssignment] {
        let taken = Set(players.filter { $0.profileID != nil }.map { $0.colorHex.lowercased() })
        let free = guestPalette.filter { !taken.contains($0.lowercased()) }
        let guests = players.indices.filter { players[$0].profileID == nil }
        var colored = players
        for (index, color) in zip(guests, free) {
            colored[index].colorHex = color
        }
        return colored
    }
}

/// Everything needed to reconstruct a game: the rules, who sat where, who
/// dealt first, and the hands played. All other game state comes from `replay()`.
nonisolated struct GameRecord: Codable, Equatable, Sendable {
    var rules: Rules
    var seats: PerSeat<SeatAssignment>
    var firstDealer: Seat
    var hands: [RecordedHand] = []

    /// Seats `players` (given in setup order) at random and picks a random first dealer.
    static func seating(
        _ players: [SeatAssignment],
        rules: Rules,
        using rng: inout some RandomNumberGenerator
    ) -> GameRecord {
        precondition(players.count == 4, "A game needs exactly four players")
        let order = players.shuffled(using: &rng)
        return GameRecord(
            rules: rules,
            seats: PerSeat { order[$0.rawValue] },
            firstDealer: Seat.allCases.randomElement(using: &rng)!
        )
    }

    static func seating(_ players: [SeatAssignment], rules: Rules) -> GameRecord {
        var rng = SystemRandomNumberGenerator()
        return seating(players, rules: rules, using: &rng)
    }

    mutating func record(_ hand: Hand, at date: Date = Date()) {
        hands.append(RecordedHand(recordedAt: date, hand: hand))
    }

    mutating func removeHand(id: RecordedHand.ID) {
        hands.removeAll { $0.id == id }
    }

    func seat(ofProfile id: UUID) -> Seat? {
        Seat.allCases.first { seats[$0].profileID == id }
    }

    /// Where the profile's player finished, or nil if they didn't play in this game.
    func result(forProfile id: UUID) -> Standing? {
        guard let seat = seat(ofProfile: id) else { return nil }
        return replay().standings.first { $0.seat == seat }
    }

    func replay() -> GameReplay {
        var points = PerSeat(repeating: rules.startingPoints)
        var round = Round(dealer: firstDealer)
        var isOver = false
        var entries: [ReplayedHand] = []
        entries.reserveCapacity(hands.count)

        for recorded in hands {
            let deltas = ScoringEngine.deltas(for: recorded.hand, honba: round.honba, rules: rules)
            entries.append(ReplayedHand(recorded: recorded, round: round, deltas: deltas))
            points = points + deltas
            if !isOver {
                isOver = round.advance(after: recorded.hand)
            }
        }
        return GameReplay(entries: entries, points: points, round: round, isOver: isOver)
    }
}

/// Where the game is between hands.
nonisolated struct Round: Equatable, Sendable {
    var wind: Wind = .east
    var dealer: Seat
    /// Which dealer of this wind is dealing, 1 to 4.
    var number = 1
    var honba = 0

    /// Short form, such as 東1.
    var label: String { "\(wind.character)\(number)" }
    /// Long form, such as East Round 1.
    var title: String { "\(wind.label) Round \(number)" }

    /// Moves to the next hand. Returns true when this hand finished the North round,
    /// which ends the game.
    mutating func advance(after hand: Hand) -> Bool {
        switch hand {
        case .adjustment:
            return false
        case .falseWin, .drawOut:
            honba += 1
            return false
        case .selfDraw(let winner, _), .discard(let winner, _, _):
            if winner == dealer {
                honba += 1
                return false
            }
            honba = 0
            dealer = dealer.next
            if number < 4 {
                number += 1
                return false
            }
            number = 1
            if wind == .north { return true }
            wind = wind.next
            return false
        }
    }
}

/// A hand together with the round it was played in and what it paid.
nonisolated struct ReplayedHand: Identifiable, Sendable {
    let recorded: RecordedHand
    let round: Round
    let deltas: PerSeat<Int>

    var id: UUID { recorded.id }
    var hand: Hand { recorded.hand }
}

nonisolated struct Standing: Equatable, Sendable {
    let seat: Seat
    let points: Int
    /// 1 to 4. Tied players share a place, and the next place is skipped.
    let place: Int
}

/// The result of replaying a game's hands.
nonisolated struct GameReplay: Sendable {
    let entries: [ReplayedHand]
    let points: PerSeat<Int>
    /// The round the next hand will be played in.
    let round: Round
    let isOver: Bool

    var standings: [Standing] {
        Seat.allCases
            .sorted { points[$0] != points[$1] ? points[$0] > points[$1] : $0 < $1 }
            .map { seat in
                let ahead = Seat.allCases.filter { points[$0] > points[seat] }.count
                return Standing(seat: seat, points: points[seat], place: ahead + 1)
            }
    }

    /// The winning hand that paid its winner the most.
    var biggestWin: ReplayedHand? {
        entries
            .filter { $0.hand.winner != nil }
            .max { $0.deltas[$0.hand.winner!] < $1.deltas[$1.hand.winner!] }
    }
}

// MARK: - Storage format

nonisolated extension GameRecord {
    /// Saved games are stored as this JSON. `GameRecordFormatTests` pins a sample
    /// of it: a change that breaks decoding of existing saves fails that test.
    init(jsonData: Data) throws {
        self = try JSONDecoder().decode(GameRecord.self, from: jsonData)
    }

    func jsonData() throws -> Data {
        try JSONEncoder().encode(self)
    }
}
