# 0001: A game is a log of hands, and its state is replayed

**Status:** Accepted, 2026-12-02

## Context

The first version stored a game's current state (each player's points, dealer seat, prevailing wind, honba) on a SwiftData model and changed it after every hand. The history was a separate log that nothing read back. This caused three problems:

- **No undo.** Manual adjust could fix points but not the dealer, round or honba.
- **Duplicate state drifted.** Profile ids were kept in a list ordered by the setup slots, while the intro shuffle changed each player's seat. Results were saved to the wrong profile. History rows had no round number to show, so they showed the dealer's seat instead.
- **Every model change was a migration.** The app wiped all data, profiles included, whenever the schema version went up.

## Decision

A game is `GameRecord`: its rules, the four seats, the first dealer and the list of hands played. Everything else comes from `GameRecord.replay()`, a pure function in `MahjongTracker/Core`:

- the points
- the dealer, wind, round number and honba
- whether the game is over
- each hand's round and payments

SwiftData stores the record as JSON on one `Game` model. Profiles are found in finished games by id instead of keeping their own copy of results.

The pure logic lives in `MahjongTracker/Core` and uses only Foundation. The app compiles those files directly through its synced folder. `Package.swift` builds the same folder as a library, so `swift test` covers it without adding a test target to the Xcode project.

## Consequences

- **Undo, deleting a past hand and correcting a past hand all fall out of the design.** Change the list, then replay. A game is at most a few hundred hands, so replaying on every render is cheap.
- **Duplicate state is gone,** so it can't drift.
- **Saved data must keep decoding.** `GameRecordFormatTests` pins a sample of the JSON. A new field needs a default via `decodeIfPresent`; don't edit the sample to make the test pass.
- **Game data can't be queried with SwiftData predicates,** for example "games where Amy came first". Profile results decode the finished games in memory, which is fine at this scale. If that stops being true, add a stored index field to `Game` beside the record, not instead of it.

## Extending

- **A new kind of hand.** Add a case to `Hand`. The compiler then points to every switch that must handle it: `ScoringEngine.deltas`, `Round.advance`, `ReplayedHand.summary` and `Hand.winner`. Add replay tests for its round effect.
- **A new rule setting,** such as a different deal-in payment style. Add it to `Rules` with a default, and decode it with `decodeIfPresent` so old saves still load. Read it in `ScoringEngine.deltas`, and add the control in `StartView`'s settings sheet.
- **Editing a past hand.** Replace the hand in `GameRecord.hands` (same id) and save. The rest of the game rescores itself.
