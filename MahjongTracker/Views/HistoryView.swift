import SwiftUI

struct HistoryView: View {
    let record: GameRecord
    var onDelete: (RecordedHand.ID) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var pendingDeletion: ReplayedHand? = nil

    var body: some View {
        let entries = record.replay().entries.reversed()
        let names = record.seats.map(\.name)
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No History Yet",
                        systemImage: "clock",
                        description: Text("Scored hands will appear here.")
                    )
                } else {
                    List(entries) { entry in
                        HistoryRowView(entry: entry, seats: record.seats)
                            .listRowBackground(MahjongTheme.tileBackground)
                            .swipeActions {
                                Button("Delete", role: .destructive) { pendingDeletion = entry }
                            }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .listRowSeparatorTint(Color.white.opacity(0.10))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(MahjongTheme.feltDark)
            .navigationTitle("Score History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.feltDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert(
                "Delete Hand?",
                isPresented: Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
                presenting: pendingDeletion
            ) { entry in
                Button("Delete", role: .destructive) { onDelete(entry.id) }
                Button("Cancel", role: .cancel) {}
            } message: { entry in
                Text("“\(entry.summary(names: names))” will be removed. Every later hand is rescored as if it never happened.")
            }
        }
    }
}
