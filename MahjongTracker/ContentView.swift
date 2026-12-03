import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(
        filter: #Predicate<Game> { $0.endedAt == nil },
        sort: \Game.createdAt,
        order: .reverse
    )
    private var activeGames: [Game]

    @Environment(\.modelContext) private var context
    @State private var showSplash = true
    @State private var confirmAbandon = false

    /// The newest unfinished game whose saved data can be read.
    private var activeGame: (game: Game, record: GameRecord)? {
        for game in activeGames {
            if let record = game.record { return (game, record) }
        }
        return nil
    }

    var body: some View {
        let active = activeGame
        Group {
            if showSplash {
                SplashView(
                    hasActiveGame: active != nil,
                    onNewGame: {
                        if active != nil {
                            confirmAbandon = true
                        } else {
                            showSplash = false
                        }
                    },
                    onContinue: { showSplash = false }
                )
            } else if let active {
                GameBoardView(game: active.game, record: active.record)
            } else {
                StartView(onReturnToMenu: { showSplash = true })
            }
        }
        .tint(MahjongTheme.tableFelt)
        .onChange(of: active == nil) { _, noGame in
            if noGame { showSplash = true }
        }
        .alert("Abandon Current Game?", isPresented: $confirmAbandon) {
            Button("Abandon", role: .destructive) {
                if let game = active?.game { context.delete(game) }
                showSplash = false
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The game in progress will be deleted and won't count toward anyone's results.")
        }
    }
}
