import SwiftUI
import SwiftData

/// One of the four player rows on the setup screen.
private struct PlayerSlot: Identifiable {
    let index: Int
    var id: Int { index }
}

struct StartView: View {
    var onReturnToMenu: () -> Void
    @Environment(\.modelContext) private var context

    /// The four players in setup order. A player with no profile is a guest.
    @State private var players: [SeatAssignment] = (0..<4).map(Self.guest)
    @State private var profilePickerSlot: PlayerSlot? = nil
    @State private var rules = Rules()
    @State private var showSettings = false

    var body: some View {
        ZStack {
            MahjongTheme.feltDeeper.ignoresSafeArea()

            VStack(spacing: 0) {
                // ── Header ──────────────────────────────────────────
                HStack {
                    Button { onReturnToMenu() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(MahjongTheme.primaryText)
                    }
                    Spacer()
                    Text("New Game")
                        .font(.title)
                        .foregroundColor(MahjongTheme.primaryText)
                    Spacer()
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.title3).bold()
                            .foregroundColor(MahjongTheme.primaryText)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 20)
                .background(MahjongTheme.feltDark.ignoresSafeArea(edges: .top))

                // ── Player slots ─────────────────────────────────────
                VStack(spacing: MahjongTheme.Layout.gridSpacing) {
                    ForEach(0..<4, id: \.self) { i in
                        Button { profilePickerSlot = PlayerSlot(index: i) } label: {
                            HStack(spacing: 8) {
                                Text("P\(i + 1)")
                                    .foregroundColor(MahjongTheme.secondaryText)
                                    .frame(width: MahjongTheme.Layout.playerLabelWidth, alignment: .leading)
                                if !players[i].colorHex.isEmpty {
                                    Circle()
                                        .fill(Color(hex: players[i].colorHex))
                                        .frame(width: MahjongTheme.Layout.colorDot, height: MahjongTheme.Layout.colorDot)
                                }
                                if !players[i].emoji.isEmpty {
                                    Text(players[i].emoji)
                                }
                                Text(players[i].name)
                                    .font(.system(size: 24))
                                    .foregroundColor(players[i].profileID == nil ? MahjongTheme.secondaryText : MahjongTheme.primaryText)
                                    .fontWeight(players[i].profileID == nil ? .regular : .semibold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(MahjongTheme.secondaryText)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(.horizontal, 14)
                            .background(MahjongTheme.tileBackground)
                            .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.tile))
                            .overlay(
                                RoundedRectangle(cornerRadius: MahjongTheme.Radius.tile)
                                    .stroke(
                                        players[i].profileID != nil
                                            ? Color(hex: players[i].colorHex).opacity(MahjongTheme.Opacity.customBorder)
                                            : Color.white.opacity(MahjongTheme.Opacity.tileBorder),
                                        lineWidth: players[i].profileID != nil
                                            ? MahjongTheme.Layout.profileBorderWidth
                                            : MahjongTheme.Layout.tileBorderWidth
                                    )
                            )
                        }.buttonStyle(.plain)
                    }
                }
                .frame(maxHeight: .infinity)
                .padding(.horizontal)
                .padding(.vertical, MahjongTheme.Layout.gridSpacing)

                // ── Start Game ───────────────────────────────────────
                Button { startGame() } label: {
                    Text("Start Game")
                        .font(.title2.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                }
                .buttonStyle(.borderedProminent)
                .tint(MahjongTheme.tableFelt)
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheetView(rules: $rules)
        }
        .sheet(item: $profilePickerSlot) { picked in
            let slot = picked.index
            let usedIDs = Set(players.indices.filter { $0 != slot }.compactMap { players[$0].profileID })
            ProfilePickerSheet(
                slotLabel: "Player \(slot + 1)",
                usedProfileIDs: usedIDs,
                onSelect: { profile in
                    players[slot] = SeatAssignment(
                        profileID: profile.id,
                        name: profile.name,
                        emoji: profile.emoji,
                        colorHex: profile.colorHex
                    )
                },
                onClear: { players[slot] = Self.guest(slot) }
            )
        }
    }

    private static let defaultPalette = ["#E74C3C", "#3498DB", "#2ECC71", "#F39C12"]

    nonisolated private static func guest(_ slot: Int) -> SeatAssignment {
        SeatAssignment(name: "Player \(slot + 1)")
    }

    private func startGame() {
        // Guests get the palette colors that no profile player is already using.
        let usedColors = Set(players.filter { $0.profileID != nil }.map { $0.colorHex.lowercased() })
        var available = Self.defaultPalette.filter { !usedColors.contains($0.lowercased()) }
        var seated = players
        for i in seated.indices where seated[i].profileID == nil {
            seated[i].colorHex = available.isEmpty
                ? Self.defaultPalette[i % Self.defaultPalette.count]
                : available.removeFirst()
        }
        context.insert(Game(record: .seating(seated, rules: rules)))
    }
}

private struct SettingsSheetView: View {
    @Binding var rules: Rules
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $rules.startingPoints, in: 1000...100000, step: 1000) {
                        HStack {
                            Text("Starting Points")
                                .foregroundColor(MahjongTheme.primaryText)
                            Spacer()
                            Text("\(rules.startingPoints)")
                                .foregroundColor(MahjongTheme.secondaryText)
                        }
                    }
                    Stepper(value: $rules.multiplier, in: 1...1000) {
                        HStack {
                            Text("Multiplier")
                                .foregroundColor(MahjongTheme.primaryText)
                            Spacer()
                            Text("\(rules.multiplier)×")
                                .foregroundColor(MahjongTheme.secondaryText)
                        }
                    }
                    Stepper(value: $rules.minFan, in: 0...5) {
                        HStack {
                            Text("Minimum Fan")
                                .foregroundColor(MahjongTheme.primaryText)
                            Spacer()
                            Text(rules.minFan == 0 ? "None" : "\(rules.minFan)")
                                .foregroundColor(MahjongTheme.secondaryText)
                        }
                    }
                    Stepper(value: $rules.falseWinPenalty, in: 100...10000, step: 100) {
                        HStack {
                            Text("False Win Penalty")
                                .foregroundColor(MahjongTheme.primaryText)
                            Spacer()
                            Text("\(rules.falseWinPenalty) pts")
                                .foregroundColor(MahjongTheme.secondaryText)
                        }
                    }
                } footer: {
                    Text("Multiplier scales all payments. At \(rules.multiplier)×, a 3-fan tsumo pays \(ScoringEngine.points(for: 3) * rules.multiplier) per player. False win penalty is flat — not scaled by multiplier.")
                        .foregroundColor(MahjongTheme.secondaryText)
                }
                .listRowBackground(MahjongTheme.tileBackground)
            }
            .scrollContentBackground(.hidden)
            .background(MahjongTheme.feltDark)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.feltDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
