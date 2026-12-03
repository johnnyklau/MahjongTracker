import SwiftUI
import SwiftData

/// The grid of saved profiles with a New card, plus editing and deleting from
/// each card's context menu. Used by the Players screen and the profile picker.
struct ProfileGrid: View {
    var isUsed: (UserProfile) -> Bool = { _ in false }
    var onTap: (UserProfile) -> Void

    @Environment(\.modelContext) private var context
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]

    @State private var showingAddForm = false
    @State private var editingProfile: UserProfile? = nil
    @State private var pendingDeletion: UserProfile? = nil

    private let columns = Array(repeating: GridItem(.flexible()), count: 3)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: MahjongTheme.Layout.gridSpacing) {
                ForEach(profiles) { profile in
                    ProfileCard(profile: profile, isUsed: isUsed(profile))
                        .onTapGesture { onTap(profile) }
                        .contextMenu {
                            Button("Edit") { editingProfile = profile }
                            Button("Delete", role: .destructive) { pendingDeletion = profile }
                        }
                }
                AddProfileCard { showingAddForm = true }
            }
            .padding()
        }
        .sheet(isPresented: $showingAddForm) {
            ProfileFormView(title: "New Profile", draft: ProfileDraft()) { draft in
                context.insert(UserProfile(name: draft.name, emoji: draft.emoji, colorHex: draft.color.toHex()))
            }
        }
        .sheet(item: $editingProfile) { profile in
            ProfileFormView(title: "Edit Profile", draft: ProfileDraft(profile)) { draft in
                profile.name = draft.name
                profile.emoji = draft.emoji
                profile.colorHex = draft.color.toHex()
            }
        }
        .alert(
            "Delete \(pendingDeletion?.name ?? "Profile")?",
            isPresented: Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
            presenting: pendingDeletion
        ) { profile in
            Button("Delete", role: .destructive) { context.delete(profile) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("The profile and its results page will be removed. Games already played are not changed.")
        }
    }
}

// MARK: - Profile Card

struct ProfileCard: View {
    let profile: UserProfile
    let isUsed: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text(profile.emoji.isEmpty ? "👤" : profile.emoji)
                .font(.largeTitle)
            Text(profile.name)
                .font(.caption.bold())
                .foregroundColor(MahjongTheme.primaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(MahjongTheme.tileBackground)
        .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.profileCard))
        .overlay(
            RoundedRectangle(cornerRadius: MahjongTheme.Radius.profileCard)
                .strokeBorder(Color(hex: profile.colorHex), lineWidth: MahjongTheme.Layout.profileBorderWidth)
        )
        .opacity(isUsed ? MahjongTheme.Opacity.profileDimmed : 1)
    }
}

// MARK: - Add Profile Card

struct AddProfileCard: View {
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.title2)
                    .foregroundColor(MahjongTheme.secondaryText)
                Text("New")
                    .font(.caption.bold())
                    .foregroundColor(MahjongTheme.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(MahjongTheme.tileBackground)
            .clipShape(RoundedRectangle(cornerRadius: MahjongTheme.Radius.profileCard))
            .overlay(
                RoundedRectangle(cornerRadius: MahjongTheme.Radius.profileCard)
                    .strokeBorder(style: StrokeStyle(lineWidth: MahjongTheme.Layout.tileBorderWidth, dash: MahjongTheme.Layout.addCardDash))
                    .foregroundColor(MahjongTheme.secondaryText.opacity(MahjongTheme.Opacity.dashBorder))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Profile Form

struct ProfileDraft {
    var name = ""
    var emoji = ""
    var color = Color(hex: "#5E8CF0")
}

extension ProfileDraft {
    init(_ profile: UserProfile) {
        self.init(name: profile.name, emoji: profile.emoji, color: Color(hex: profile.colorHex))
    }
}

/// Create or edit a profile. `onSave` gets the draft with the name trimmed.
struct ProfileFormView: View {
    let title: LocalizedStringKey
    var onSave: (ProfileDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: ProfileDraft

    init(title: LocalizedStringKey, draft: ProfileDraft, onSave: @escaping (ProfileDraft) -> Void) {
        self.title = title
        self.onSave = onSave
        _draft = State(initialValue: draft)
    }

    private var trimmedName: String { draft.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Emoji") {
                    TextField("e.g. 🐯", text: $draft.emoji)
                        .font(.largeTitle)
                        .multilineTextAlignment(.center)
                        .foregroundColor(MahjongTheme.primaryText)
                        .onChange(of: draft.emoji) { _, new in
                            let first = String(new.prefix(1))
                            if new != first { draft.emoji = first }
                        }
                }
                .listRowBackground(MahjongTheme.tileBackground)
                Section("Name") {
                    TextField("Username", text: $draft.name)
                        .foregroundColor(MahjongTheme.primaryText)
                }
                .listRowBackground(MahjongTheme.tileBackground)
                Section("Color") {
                    ColorPicker("Profile Color", selection: $draft.color, supportsOpacity: false)
                        .foregroundColor(MahjongTheme.primaryText)
                }
                .listRowBackground(MahjongTheme.tileBackground)
            }
            .scrollContentBackground(.hidden)
            .background(MahjongTheme.panelDark)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(MahjongTheme.panelDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(MahjongTheme.primaryText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var saved = draft
                        saved.name = trimmedName
                        onSave(saved)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(MahjongTheme.primaryText)
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
