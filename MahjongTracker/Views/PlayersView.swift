import SwiftData
import SwiftUI

struct PlayersView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedProfile: UserProfile? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                MahjongTheme.panelDark.ignoresSafeArea()
                ProfileGrid { selectedProfile = $0 }
            }
            .navigationTitle("Players")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.feltDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(MahjongTheme.primaryText)
                }
            }
            .sheet(item: $selectedProfile) { profile in
                ProfileResultsSheet(profile: profile)
            }
        }
    }
}

// MARK: - Profile Results Sheet

/// A profile's finished games, newest first, worked out from the games themselves.
private struct ProfileResultsSheet: View {
    let profile: UserProfile
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Game> { $0.endedAt != nil }, sort: \Game.endedAt, order: .reverse)
    private var finishedGames: [Game]

    private struct Result: Identifiable {
        let id: UUID
        let date: Date
        let points: Int
        let place: Int
    }

    private var results: [Result] {
        finishedGames.compactMap { game in
            guard let record = game.record,
                  let seat = record.seat(ofProfile: profile.id),
                  let standing = record.replay().standings.first(where: { $0.seat == seat })
            else { return nil }
            return Result(id: game.id, date: game.endedAt ?? game.createdAt, points: standing.points, place: standing.place)
        }
    }

    private let placeLabels = ["🥇", "🥈", "🥉", "4️⃣"]

    var body: some View {
        let results = self.results
        NavigationStack {
            Group {
                if results.isEmpty {
                    ContentUnavailableView(
                        "No Games Played",
                        systemImage: "gamecontroller",
                        description: Text("Results will appear here after \(profile.name) plays a game.")
                    )
                } else {
                    List(results) { result in
                        HStack(spacing: 12) {
                            Text(placeLabels[result.place - 1])
                                .font(.title3)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(result.points) pts")
                                    .font(.body.monospacedDigit().weight(.semibold))
                                    .foregroundColor(MahjongTheme.primaryText)
                                Text(result.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(MahjongTheme.secondaryText)
                            }

                            Spacer()

                            Text(placeName(result.place))
                                .font(.caption.bold())
                                .foregroundColor(MahjongTheme.secondaryText)
                        }
                        .listRowBackground(MahjongTheme.tileBackground)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .listRowSeparatorTint(Color.white.opacity(0.10))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(MahjongTheme.feltDark)
            .navigationTitle("\(profile.emoji.isEmpty ? "" : profile.emoji + " ")\(profile.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.feltDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundStyle(MahjongTheme.primaryText)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func placeName(_ place: Int) -> String {
        switch place {
        case 1: String(localized: "1st")
        case 2: String(localized: "2nd")
        case 3: String(localized: "3rd")
        default: String(localized: "4th")
        }
    }
}
