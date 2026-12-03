import SwiftUI
import SwiftData
import OSLog

private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "MahjongTracker", category: "GameBoard")

struct GameBoardView: View {
    let game: Game
    let record: GameRecord
    @Environment(\.modelContext) private var context

    private enum ActiveSheet: Identifiable {
        case scoring(winner: Seat), adjust, falseWin, history, handReference
        var id: String {
            switch self {
            case .scoring(let winner): "scoring-\(winner.rawValue)"
            case .adjust: "adjust"
            case .falseWin: "falseWin"
            case .history: "history"
            case .handReference: "handReference"
            }
        }
    }

    private enum Confirmation { case drawOut, endGame, undo }

    @State private var activeSheet: ActiveSheet? = nil
    @State private var confirmation: Confirmation? = nil
    /// The player chose End Game. An automatic end comes from the replay instead.
    @State private var endRequested = false

    // Help tip
    @State private var showHelpTip = false
    @AppStorage(AppStorageKeys.hasSeenHelpTip) private var hasSeenHelpTip = false
    @State private var helpTask: Task<Void, Never>? = nil

    // Intro animation
    private enum IntroPhase { case shuffling, dealerSpin, playing }
    @State private var introPhase: IntroPhase = .playing
    /// Which seat's tile is drawn in each board slot. Only differs from the seat itself during the intro shuffle.
    @State private var displayOrder: [Seat] = Seat.allCases
    @State private var highlightedSlot: Seat? = nil

    // Splash text overlay
    @State private var splashText: String? = nil
    @State private var splashTask: Task<Void, Never>? = nil

    private let sideWidth: CGFloat = MahjongTheme.Layout.sideWidth
    private let edgeHeight: CGFloat = MahjongTheme.Layout.edgeHeight

    var body: some View {
        let replay = record.replay()
        let showGameOver = introPhase == .playing && (replay.isOver || endRequested)

        GeometryReader { geo in
            let size = geo.size
            let centerH = size.height - 2 * edgeHeight
            let boxSize = min(size.width - 2 * sideWidth, centerH)

            ZStack {
                MahjongTheme.feltDark
                    .ignoresSafeArea()

                ForEach(Seat.allCases) { slot in
                    let seat = displayOrder[slot.rawValue]
                    placed(at: slot, in: size) {
                        PlayerTileView(
                            seat: record.seats[seat],
                            points: replay.points[seat],
                            seatWind: seat.wind(dealer: replay.round.dealer),
                            isDealer: introPhase == .playing && replay.round.dealer == seat,
                            onTap: { if introPhase == .playing { activeSheet = .scoring(winner: seat) } }
                        )
                    }
                }

                if let slot = highlightedSlot {
                    placed(at: slot, in: size) {
                        RoundedRectangle(cornerRadius: MahjongTheme.Radius.tile)
                            .stroke(Color.yellow, lineWidth: MahjongTheme.Layout.dealerStrokeWidth)
                            .shadow(color: Color.yellow.opacity(MahjongTheme.Opacity.dealerGlow), radius: MahjongTheme.Layout.dealerGlowRadius)
                    }
                    .transition(.opacity)
                    .zIndex(5)
                }

                // Center box — square, rotates to face the dealer
                if introPhase == .playing {
                    CenterBoxView(
                        round: replay.round,
                        canUndo: !record.hands.isEmpty,
                        onHandReference: { activeSheet = .handReference },
                        onHistory: { activeSheet = .history },
                        onManualAdjust: { activeSheet = .adjust },
                        onFalseWin: { activeSheet = .falseWin },
                        onDrawOut: { confirmation = .drawOut },
                        onUndo: { confirmation = .undo },
                        onEndGame: { confirmation = .endGame },
                        onHelp: showHelpTipWithAutoDismiss
                    )
                    .frame(width: boxSize, height: boxSize)
                    .rotationEffect(.degrees(-Double(replay.round.dealer.rawValue) * 90))
                    .position(x: size.width / 2, y: size.height / 2)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }

                if showGameOver {
                    GameOverCard(
                        record: record,
                        replay: replay,
                        isAutoEnd: replay.isOver,
                        onDone: finish,
                        onBack: {
                            if replay.isOver {
                                confirmation = .undo
                            } else {
                                endRequested = false
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .zIndex(20)
                }

                if let text = splashText {
                    SplashLabel(text: text)
                        .frame(maxWidth: size.width * 0.85)
                        .position(x: size.width / 2, y: size.height / 2)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .zIndex(15)
                }

                // Help tooltip — fixed above the bottom tile
                if showHelpTip {
                    HelpTooltip {
                        withAnimation { showHelpTip = false }
                    }
                    .frame(maxWidth: MahjongTheme.Layout.tooltipMaxWidth)
                    .position(x: size.width / 2, y: size.height - edgeHeight - 60)
                    .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .bottom)))
                    .zIndex(10)
                }
            }
            .animation(.default, value: showGameOver)
            .task {
                // Single consolidated task — SwiftUI auto-cancels on view disappear
                guard !game.introCompleted else {
                    await showFirstTimeHelpTip()
                    return
                }
                await runIntro()
            }
        }
        .padding(.horizontal, 2)
        .background(MahjongTheme.feltDark)
        .ignoresSafeArea(edges: .horizontal)
        .onDisappear {
            splashTask?.cancel()
            helpTask?.cancel()
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .scoring(let winner):
                ScoringSheetView(record: record, initialWinner: winner, onRecord: recordHand)
            case .adjust:
                ManualAdjustView(record: record, onRecord: recordHand)
            case .falseWin:
                FoulHandView(record: record, onRecord: recordHand)
            case .history:
                HistoryView(record: record, onDelete: deleteHand)
            case .handReference:
                HandReferenceView()
            }
        }
        .alert(
            confirmationTitle(replay),
            isPresented: Binding(get: { confirmation != nil }, set: { if !$0 { confirmation = nil } }),
            presenting: confirmation
        ) { kind in
            switch kind {
            case .drawOut:
                Button("Confirm", role: .destructive) {
                    recordHand(.drawOut)
                    showSplash("Draw Out")
                }
            case .endGame:
                Button("End Game", role: .destructive) { endRequested = true }
            case .undo:
                Button("Undo", role: .destructive) {
                    if let last = record.hands.last { deleteHand(last.id) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { kind in
            switch kind {
            case .drawOut:
                Text("No winner this round. Dealer stays and honba increments.")
            case .endGame:
                Text("This will end the current game and record everyone's results.")
            case .undo:
                Text("Scores, dealer and round go back to before this hand.")
            }
        }
        .onChange(of: replay.round.label) { _, _ in
            guard introPhase == .playing, !replay.isOver else { return }
            showSplash(replay.round.title)
        }
    }

    private func confirmationTitle(_ replay: GameReplay) -> String {
        switch confirmation {
        case .drawOut: "Draw Out?"
        case .endGame: "End Game?"
        case .undo:
            if let last = replay.entries.last {
                "Undo “\(last.summary(names: record.seats.map(\.name)))”?"
            } else {
                "Undo Last Hand?"
            }
        case nil: ""
        }
    }

    // MARK: - Actions

    private func recordHand(_ hand: Hand) {
        game.update { $0.record(hand) }
    }

    private func deleteHand(_ id: RecordedHand.ID) {
        game.update { $0.removeHand(id: id) }
    }

    private func finish() {
        game.endedAt = .now
        do {
            try context.save()
        } catch {
            logger.error("Failed to save finished game: \(error)")
        }
    }

    // MARK: - Help tip

    private func showFirstTimeHelpTip() async {
        guard !hasSeenHelpTip else { return }
        hasSeenHelpTip = true
        withAnimation { showHelpTip = true }
        try? await Task.sleep(for: .seconds(MahjongTheme.Timing.helpAutoDismiss))
        withAnimation { showHelpTip = false }
    }

    private func showHelpTipWithAutoDismiss() {
        helpTask?.cancel()
        withAnimation { showHelpTip = true }
        helpTask = Task {
            try? await Task.sleep(for: .seconds(MahjongTheme.Timing.helpAutoDismiss))
            guard !Task.isCancelled else { return }
            withAnimation { showHelpTip = false }
        }
    }

    // MARK: - Intro Animation

    /// Plays the seat shuffle and dealer spin. Both results were already decided
    /// when the game was created; the animation only reveals them.
    private func runIntro() async {
        introPhase = .shuffling

        // --- Phase 1: Shuffle (≈3 s) ---
        showSplash("Shuffling Players", autoDismissAfter: nil)
        var delays: [Double] = []
        var t = 0.07
        while delays.reduce(0, +) < 2.6 {
            delays.append(t)
            t = min(t * 1.13, 0.55)
        }
        for delay in delays.dropLast() {
            let intermediate = Seat.allCases.shuffled()
            withAnimation(.easeInOut(duration: delay * 0.7)) { displayOrder = intermediate }
            try? await Task.sleep(for: .seconds(delay))
        }
        withAnimation(.easeInOut(duration: 0.5)) { displayOrder = Seat.allCases }
        try? await Task.sleep(for: .seconds(0.7))

        // --- Phase 2: Dealer spin (≈3 s) ---
        showSplash("Selecting the Dealer", autoDismissAfter: nil)
        introPhase = .dealerSpin
        let dealer = record.firstDealer
        let fullSteps = 16
        let totalSteps = fullSteps + dealer.rawValue + 1
        for step in 0..<totalSteps {
            let progress = Double(step) / Double(totalSteps - 1)
            let delay = 0.05 + progress * progress * 0.45
            withAnimation(.easeInOut(duration: MahjongTheme.Timing.spinStep)) {
                highlightedSlot = Seat(rawValue: step % 4)
            }
            try? await Task.sleep(for: .seconds(delay))
        }
        try? await Task.sleep(for: .seconds(MahjongTheme.Timing.selectionPause))

        // Complete intro
        game.introCompleted = true
        withAnimation { introPhase = .playing; highlightedSlot = nil }
        clearSplash()
        await showFirstTimeHelpTip()
    }

    // MARK: - Splash helpers

    private func showSplash(_ text: String, autoDismissAfter seconds: Double? = 2.5) {
        splashTask?.cancel()
        withAnimation(.easeOut(duration: MahjongTheme.Timing.splashFade)) { splashText = text }
        guard let seconds else { return }
        splashTask = Task {
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: MahjongTheme.Timing.splashFade)) { splashText = nil }
        }
    }

    private func clearSplash() {
        splashTask?.cancel()
        splashTask = nil
        withAnimation(.easeIn(duration: 0.25)) { splashText = nil }
    }

    // MARK: - Layout

    /// Sizes, rotates and positions `content` to fill a seat's slot on the board,
    /// facing the player who sits there.
    @ViewBuilder
    private func placed<Content: View>(at slot: Seat, in size: CGSize, @ViewBuilder content: () -> Content) -> some View {
        let centerH = size.height - 2 * edgeHeight
        switch slot {
        case .bottom:
            content()
                .frame(width: size.width, height: edgeHeight - 10)
                .position(x: size.width / 2, y: size.height - edgeHeight / 2)
        case .right:
            content()
                .frame(width: centerH, height: sideWidth - 5)
                .rotationEffect(.degrees(-90))
                .frame(width: sideWidth, height: centerH)
                .position(x: size.width - sideWidth / 2, y: size.height / 2)
        case .top:
            content()
                .frame(width: size.width, height: edgeHeight - 10)
                .rotationEffect(.degrees(180))
                .position(x: size.width / 2, y: edgeHeight / 2)
        case .left:
            content()
                .frame(width: centerH, height: sideWidth - 5)
                .rotationEffect(.degrees(90))
                .frame(width: sideWidth, height: centerH)
                .position(x: sideWidth / 2, y: size.height / 2)
        }
    }
}
