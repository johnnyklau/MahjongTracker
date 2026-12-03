# AGENTS.md

## Build and test

- `swift test` runs the game-logic tests in `Tests/MahjongCoreTests` (pure code in `MahjongTracker/Core`).
- `xcodebuild -project MahjongTracker.xcodeproj -scheme MahjongTracker -destination 'generic/platform=iOS Simulator' build` builds the app.
- Code in `MahjongTracker/Core` must import only Foundation and mark its types and extensions `nonisolated`. The app target defaults to `@MainActor`, and the package does not.

## Agent skills

### Issue tracker

Issues live in GitHub Issues (FeeshSushi/MahjongTracker), via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.
