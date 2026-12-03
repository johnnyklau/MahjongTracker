import SwiftUI

struct GameOverCard: View {
    let record: GameRecord
    let replay: GameReplay
    /// True when the North round finished. False when a player chose End Game.
    let isAutoEnd: Bool
    let onDone: () -> Void
    /// Undo the last hand (automatic end) or go back to the game (chosen end).
    let onBack: () -> Void

    private let placeLabels = ["🥇", "🥈", "🥉", "4️⃣"]

    var body: some View {
        ZStack {
            Color.black.opacity(MahjongTheme.Opacity.gameOverScrim)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 4) {
                    Text("GAME OVER")
                        .font(.largeTitle.bold())
                        .foregroundColor(MahjongTheme.primaryText)
                    Text(isAutoEnd ? "North Round Complete" : "Game Ended")
                        .font(.subheadline)
                        .foregroundColor(MahjongTheme.secondaryText)
                }
                .padding(.top, 24)
                .padding(.bottom, 16)

                Divider()
                    .background(Color.white.opacity(MahjongTheme.Opacity.cardDivider))

                // Rankings
                VStack(spacing: 12) {
                    ForEach(replay.standings, id: \.seat) { standing in
                        let player = record.seats[standing.seat]
                        HStack(spacing: 10) {
                            Text(placeLabels[standing.place - 1])
                                .font(.title3)

                            Text("\(player.emoji) \(player.name)")
                                .font(.body.weight(.semibold))
                                .foregroundColor(MahjongTheme.primaryText)
                                .lineLimit(1)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(standing.points)")
                                    .font(.body.monospacedDigit())
                                    .foregroundColor(MahjongTheme.primaryText)
                                DeltaText(
                                    delta: standing.points - record.rules.startingPoints,
                                    font: .caption.monospacedDigit()
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)

                // Biggest Win
                if let win = replay.biggestWin {
                    Divider()
                        .background(Color.white.opacity(MahjongTheme.Opacity.cardDivider))

                    VStack(spacing: 4) {
                        Label("Biggest Win", systemImage: "star.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(MahjongTheme.dealerText)

                        Text(win.summary(names: record.seats.map(\.name)))
                            .font(.subheadline)
                            .foregroundColor(MahjongTheme.primaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                Divider()
                    .background(Color.white.opacity(MahjongTheme.Opacity.cardDivider))

                VStack(spacing: 8) {
                    Button(action: onDone) {
                        Text("Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(MahjongTheme.tableFelt)

                    Button(isAutoEnd ? "Undo Last Hand" : "Keep Playing", action: onBack)
                        .font(.subheadline)
                        .foregroundColor(MahjongTheme.secondaryText)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(MahjongTheme.centerCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.gameOverCard))
            .overlay(
                RoundedRectangle(cornerRadius: MahjongTheme.Radius.gameOverCard)
                    .stroke(Color.white.opacity(MahjongTheme.Opacity.overlayStroke), lineWidth: 1)
            )
            .padding(.horizontal, 32)
        }
    }
}
