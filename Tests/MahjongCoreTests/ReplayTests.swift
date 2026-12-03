import Foundation
import Testing
@testable import MahjongCore

@Suite struct ReplayTests {
    @Test func newGameStartsInEastOneWithStartingPoints() {
        let replay = makeGame(firstDealer: .top).replay()
        #expect(replay.round == Round(wind: .east, dealer: .top, number: 1, honba: 0))
        #expect(replay.points == PerSeat(repeating: 10_000))
        #expect(!replay.isOver)
    }

    @Test func dealerWinKeepsDealerAndAddsHonba() {
        let replay = makeGame(firstDealer: .right, hands: [.discard(winner: .right, discarder: .left, fan: 3)]).replay()
        #expect(replay.round == Round(wind: .east, dealer: .right, number: 1, honba: 1))
    }

    @Test func nonDealerWinPassesDealAndClearsHonba() {
        let replay = makeGame(hands: [.drawOut, .selfDraw(winner: .top, fan: 3)]).replay()
        #expect(replay.round == Round(wind: .east, dealer: .right, number: 2, honba: 0))
    }

    @Test func drawOutAndFalseWinKeepDealerAndAddHonba() {
        let replay = makeGame(hands: [.drawOut, .falseWin(offender: .left)]).replay()
        #expect(replay.round == Round(wind: .east, dealer: .bottom, number: 1, honba: 2))
    }

    @Test func adjustmentDoesNotEndTheHand() {
        let replay = makeGame(hands: [.drawOut, .adjustment(seat: .top, amount: 50, note: "")]).replay()
        #expect(replay.round.honba == 1)
        #expect(replay.points[.top] == 10_050)
    }

    @Test func fourDealerChangesMoveToTheNextWind() {
        var game = makeGame(firstDealer: .left)
        for _ in 0..<4 { game.record(nonDealerWin(game)) }
        #expect(game.replay().round == Round(wind: .south, dealer: .left, number: 1, honba: 0))
    }

    @Test func gameEndsAfterTheNorthRound() {
        var game = makeGame()
        for _ in 0..<15 { game.record(nonDealerWin(game)) }
        #expect(!game.replay().isOver)
        #expect(game.replay().round.label == "北4")
        game.record(nonDealerWin(game))
        #expect(game.replay().isOver)
    }

    @Test func handsAfterGameOverDoNotMoveTheRound() {
        var game = makeGame()
        for _ in 0..<16 { game.record(nonDealerWin(game)) }
        let ended = game.replay().round
        game.record(.drawOut)
        #expect(game.replay().round == ended)
    }

    /// Regression: history showed the dealer's seat number instead of the round number.
    @Test func eachEntryKnowsTheRoundItWasPlayedIn() {
        let game = makeGame(firstDealer: .top, hands: [
            .selfDraw(winner: .top, fan: 3),            // dealer wins: 東1, honba 0
            .discard(winner: .left, discarder: .bottom, fan: 4), // 東1, honba 1, passes deal
            .drawOut,                                     // 東2
        ])
        let rounds = game.replay().entries.map(\.round)
        #expect(rounds.map(\.label) == ["東1", "東1", "東2"])
        #expect(rounds.map(\.honba) == [0, 1, 0])
    }

    @Test func pointsAddUpAcrossHands() {
        let game = makeGame(hands: [
            .selfDraw(winner: .bottom, fan: 3),                 // dealer: +24, others -8; honba -> 1
            .discard(winner: .top, discarder: .bottom, fan: 4), // honba 1: 32 + 100 = 132
        ])
        let p = game.replay().points
        #expect(p == PerSeat { [.bottom: 10_024 - 132, .right: 9_992, .top: 9_992 + 132, .left: 9_992][$0]! })
        #expect(p.values.reduce(0, +) == 40_000)
    }

    @Test func removingTheLastHandRestoresThePreviousState() {
        var game = makeGame(hands: [.selfDraw(winner: .right, fan: 5), .drawOut])
        let before = game.replay()
        game.record(.discard(winner: .top, discarder: .left, fan: 13))
        game.removeHand(id: game.hands.last!.id)
        let after = game.replay()
        #expect(after.points == before.points)
        #expect(after.round == before.round)
    }

    @Test func removingAMiddleHandReplaysTheRest() {
        var game = makeGame(hands: [.selfDraw(winner: .right, fan: 5), .drawOut, .drawOut])
        game.removeHand(id: game.hands[0].id)
        #expect(game.replay().round == Round(wind: .east, dealer: .bottom, number: 1, honba: 2))
    }

    @Test func standingsShareTiedPlaces() {
        let game = makeGame(hands: [.adjustment(seat: .left, amount: 100, note: ""), .adjustment(seat: .bottom, amount: -50, note: "")])
        let standings = game.replay().standings
        #expect(standings.map(\.seat) == [.left, .right, .top, .bottom])
        #expect(standings.map(\.place) == [1, 2, 2, 4])
    }

    /// Regression: a large false-win penalty was shown as the game's biggest win.
    @Test func biggestWinIgnoresFalseWins() {
        let game = makeGame(hands: [.selfDraw(winner: .top, fan: 3), .falseWin(offender: .left), .discard(winner: .right, discarder: .top, fan: 5)])
        let win = game.replay().biggestWin
        #expect(win?.hand == .discard(winner: .right, discarder: .top, fan: 5))
    }

    /// Regression: results were saved to the wrong profile after the seat shuffle.
    @Test func seatingKeepsEachPlayerWithTheirProfile() {
        let players = (0..<4).map { SeatAssignment(profileID: UUID(), name: "Player \($0)") }
        for seed in 0..<50 as Range<UInt64> {
            var rng = SplitMix64(state: seed)
            let game = GameRecord.seating(players, rules: Rules(), using: &rng)
            for player in players {
                let seat = try! #require(game.seat(ofProfile: player.profileID!))
                #expect(game.seats[seat] == player)
            }
        }
    }

    @Test func seatingShufflesAndPicksEveryDealer() {
        let players = (0..<4).map { SeatAssignment(name: "Player \($0)") }
        var rng = SplitMix64(state: 7)
        var orders = Set<[String]>(), dealers = Set<Seat>()
        for _ in 0..<200 {
            let game = GameRecord.seating(players, rules: Rules(), using: &rng)
            orders.insert(game.seats.values.map(\.name))
            dealers.insert(game.firstDealer)
        }
        #expect(orders.count == 24)
        #expect(dealers.count == 4)
    }
}
