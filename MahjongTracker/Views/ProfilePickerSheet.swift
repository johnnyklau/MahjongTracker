import SwiftUI

/// Picks a profile for one player slot on the setup screen.
struct ProfilePickerSheet: View {
    let slotLabel: String
    let usedProfileIDs: Set<UUID>
    var onSelect: (UserProfile) -> Void
    var onClear: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                MahjongTheme.panelDark.ignoresSafeArea()
                ProfileGrid(isUsed: { usedProfileIDs.contains($0.id) }) { profile in
                    guard !usedProfileIDs.contains(profile.id) else { return }
                    onSelect(profile)
                    dismiss()
                }
            }
            .navigationTitle(slotLabel)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.panelDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(MahjongTheme.primaryText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Clear") { onClear(); dismiss() }
                        .foregroundStyle(MahjongTheme.primaryText)
                }
            }
        }
    }
}
