import Foundation
import Combine

enum ChatRole: String, Codable { case user, assistant }

struct ChatMessage: Identifiable, Codable, Hashable {
    let id: Int64
    let role: ChatRole
    let text: String
    let answer: AskResponse?
    let error: String?
    init(id: Int64, role: ChatRole, text: String, answer: AskResponse? = nil, error: String? = nil) {
        self.id = id; self.role = role; self.text = text; self.answer = answer; self.error = error
    }
}

struct SavedMessage: Codable, Hashable {
    let role: String
    let text: String
    let answer: AskResponse?
    let error: String?
}

struct SavedChat: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let createdAt: Int64
    let baseURL: String
    let archiveTitle: String
    let messages: [SavedMessage]
    init(id: String = UUID().uuidString, title: String, createdAt: Int64 = Int64(Date().timeIntervalSince1970 * 1000), baseURL: String = "", archiveTitle: String = "", messages: [SavedMessage]) {
        self.id = id; self.title = title; self.createdAt = createdAt; self.baseURL = baseURL; self.archiveTitle = archiveTitle; self.messages = messages
    }
}

final class ChatStore: ObservableObject {
    @Published private(set) var chats: [SavedChat] = []
    private let fileURL: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileManager: FileManager = .default) {
        let dir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        let folder = dir.appendingPathComponent("saved_chats", isDirectory: true)
        try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("chats.json")
        load()
    }

    func list() -> [SavedChat] { chats.sorted { $0.createdAt > $1.createdAt } }
    func save(_ chat: SavedChat) {
        var current = list().filter { $0.id != chat.id }
        current.insert(chat, at: 0)
        chats = current
        persist()
    }
    func delete(id: String) { chats.removeAll { $0.id == id }; persist() }
    func chat(id: String) -> SavedChat? { chats.first { $0.id == id } }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { chats = []; return }
        chats = (try? decoder.decode([SavedChat].self, from: data)) ?? []
    }
    private func persist() {
        guard let data = try? encoder.encode(list()) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }
}
