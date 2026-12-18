import SwiftUI

struct SavedChatsView: View {
    @ObservedObject var vm: ChatViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if vm.savedChats.isEmpty {
                    if #available(iOS 17.0, *) {
                        ContentUnavailableView("No saved chats", systemImage: "bookmark", description: Text("Save a chat from the bottom bar."))
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "bookmark").font(.largeTitle).foregroundStyle(.secondary)
                            Text("No saved chats").font(.headline)
                            Text("Save a chat from the bottom bar.").font(.footnote).foregroundStyle(.secondary)
                        }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    List {
                        ForEach(vm.savedChats) { chat in
                            Button { vm.loadChat(chat); dismiss() } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(chat.title).font(.body.weight(.medium)).lineLimit(2)
                                    Text(subtitle(chat)).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                            .swipeActions {
                                Button(role: .destructive) { vm.deleteChat(id: chat.id) } label: { Label("Delete", systemImage: "trash") }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Saved chats")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .onAppear { vm.refreshSavedChats() }
        }
    }

    private func subtitle(_ chat: SavedChat) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(chat.createdAt) / 1000)
        let df = DateFormatter(); df.dateStyle = .medium; df.timeStyle = .short
        let when = df.string(from: date)
        return chat.archiveTitle.isEmpty ? when : "\(chat.archiveTitle) · \(when)"
    }
}
