# MahjongTracker

[![CI](https://github.com/FeeshSushi/MahjongTracker/actions/workflows/ci.yml/badge.svg)](https://github.com/FeeshSushi/MahjongTracker/actions/workflows/ci.yml)

A native iOS scorekeeper for Hong Kong Style Mahjong. Handles all fan-based payment calculations automatically so players can focus on the game.

**Platform:** iOS 26.1+ · **Stack:** SwiftUI + SwiftData · **Storage:** Local only, no network

---

## Features

- **Automatic scoring** — Deal-in and tsumo payments from fan count with configurable multiplier
- **Honba payments** — Each honba adds 100 pts per payer (standard HK rules)
- **Dealer rotation** — Seat wind and prevailing wind progression (East → South → West → North)
- **False win (詐糊)** — Configurable flat penalty paid to all other players
- **Draw out** — No-winner round; dealer stays, honba increments
- **Manual adjust** — Point corrections with optional reason
- **Undo and edit history** — Undo the last hand, or delete any past hand and the rest are rescored
- **Auto game-over** — Ends when North round completes
- **Player profiles** — Reusable profiles with name, emoji, and color; results worked out from finished games
- **Hand reference** — 40+ hand types with English/Chinese names, fan values, and fan → points table
- **Offline** — All data stored locally via SwiftData

---

## Game Settings (per game)

| Setting | Default | Range |
|---|---|---|
| Starting Points | 10,000 | 1,000 – 100,000 |
| Multiplier | 1× | 1 – 1,000 |
| Minimum Fan | 3 | 0 – 5 |
| False Win Penalty | 384 pts | 100 – 10,000 |

---

## Project Structure

```
MahjongTracker/
├── MahjongTrackerApp.swift       # Entry point, ModelContainer
├── ContentView.swift             # Root router (splash / setup / board)
├── AppStorageKeys.swift          # UserDefaults keys
├── MahjongTheme.swift            # Design tokens (colors, radii, layout, timing)
├── Color+Hex.swift               # Hex <-> Color
│
├── Core/                         # Pure game logic. Foundation only, tested with `swift test`
│   ├── Seat.swift                # Seat (bottom/right/top/left) and PerSeat<T>
│   ├── Wind.swift                # East/South/West/North
│   ├── Rules.swift               # Per-game settings
│   ├── Hand.swift                # What happened in a hand
│   ├── GameRecord.swift          # A game: rules, seats, first dealer, hands. replay() → GameReplay
│   ├── ScoringEngine.swift       # Fan → points, and what each hand pays each seat
│   └── HandSummary.swift         # History text for a hand
│
├── Models/                       # SwiftData
│   ├── Game.swift                # Stores one GameRecord as JSON, plus endedAt / introCompleted
│   └── UserProfile.swift         # Reusable player
│
└── Views/
    ├── SplashView.swift          # Home screen (Play / Continue / New Game / Players)
    ├── StartView.swift           # New game setup, player slots, settings; seats the players
    ├── GameBoardView.swift       # 4-player board, intro animation, sheets and confirmations
    ├── BoardDecorations.swift    # Center box, help tooltip, splash text
    ├── PlayerTileView.swift      # One player's card on the board
    ├── ScoringSheetView.swift    # Score a win (tsumo or deal-in, fan, payment preview)
    ├── FoulHandView.swift        # False win — pick offender, penalty preview
    ├── ManualAdjustView.swift    # Manual point adjustment
    ├── PaymentPreview.swift      # Shared preview rows, delta text, player picker, sheet styling
    ├── HistoryView.swift         # Hands played, with swipe-to-delete
    ├── HistoryRowView.swift      # Expandable history row with per-player deltas
    ├── GameOverCard.swift        # Final standings, biggest win, undo / keep playing
    ├── HandReferenceView.swift   # Tile guide, hand types, fan → points table
    ├── PlayersView.swift         # Profile grid + per-profile results
    ├── ProfilePickerSheet.swift  # Pick a profile for a setup slot
    └── ProfileGrid.swift         # Shared profile grid, cards and add/edit form

Tests/MahjongCoreTests/           # Swift Testing suites for Core/
Package.swift                     # SwiftPM package over Core/ so the tests run without Xcode
```

---

## Architecture

**A game is a log of hands.** `GameRecord` holds the rules, who sits in each seat, the first dealer and the list of hands. Points, dealer, prevailing wind, honba, game over and each history row's round label are all computed by `GameRecord.replay()`. Undo and deleting a past hand just remove a hand and replay. See [ADR 0001](docs/adr/0001-game-as-hand-log.md).

**Seating is decided before play.** `GameRecord.seating(_:rules:)` shuffles the players and picks the first dealer when the game is created. The intro animation only reveals that result.

**Storage.** `Game` keeps the `GameRecord` as JSON in `recordData`, so new hand types or rule settings need no SwiftData migration. `GameRecordFormatTests` pins a sample of the saved format: if a change breaks decoding of existing saves, that test fails.

**Profiles.** Each seat stores a snapshot of the player (`SeatAssignment`) plus the profile's id. A profile's results are found by searching finished games for that id, so editing or deleting a profile never rewrites past games.

---

## Building and testing

CI runs both of these on every pull request and push to `main` (`.github/workflows/ci.yml`).

```sh
swift test                                    # game logic (Core/), runs on macOS in seconds
xcodebuild -project MahjongTracker.xcodeproj -scheme MahjongTracker \
  -destination 'generic/platform=iOS Simulator' build
```

---

## License

MIT. See [LICENSE](LICENSE).
