import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var baseURL: String
    @Published var selectedZimName: String
    @Published var selectedZimPath: String
    @Published var useOnDevice: Bool
    @Published var onDeviceBusy = false
    @Published var input = ""
    @Published var isSending = false
    @Published var health: HealthResponse?
    @Published var healthError: String?
    @Published var readerTarget: ReaderTarget?
    @Published var messages: [ChatMessage] = []
    @Published var savedChats: [SavedChat] = []

    private let settings: AppSettings
    private let store: ChatStore
    private let api: GroundedWikiAPI
    private let localEngine: OnDeviceZimEngine
    private var nextID: Int64 = 0

    init(settings: AppSettings, store: ChatStore, api: GroundedWikiAPI = GroundedWikiAPI(), localEngine: OnDeviceZimEngine = OnDeviceZimEngine()) {
        self.settings = settings
        self.store = store
        self.api = api
        self.localEngine = localEngine
        self.baseURL = settings.baseURL
        self.selectedZimName = settings.selectedZimName
        self.selectedZimPath = settings.selectedZimPath
        self.useOnDevice = settings.useOnDevice
        refreshSavedChats()
        refreshHealth()
    }

    func updateBaseURL(_ value: String) { baseURL = value }
    func saveBaseURL() {
        let normalized = AppSettings.normalizeBaseURL(baseURL)
        baseURL = normalized
        settings.baseURL = normalized
        refreshHealth()
    }

    func selectZim(name: String, path: String) {
        selectedZimName = name
        selectedZimPath = OnDeviceZimEngine.normalizePath(path)
        settings.selectZim(name: selectedZimName, path: selectedZimPath)
        if useOnDevice { refreshHealth() }
    }

    func useLocalPath(_ path: String) {
        let normalized = OnDeviceZimEngine.normalizePath(path)
        let name = URL(fileURLWithPath: normalized).lastPathComponent
        selectZim(name: name, path: normalized)
        if !useOnDevice { setOnDeviceMode(true) }
    }

    func clearZim() {
        selectedZimName = ""; selectedZimPath = ""; settings.clearZim()
        if useOnDevice { health = nil; healthError = "Select a local ZIM file" }
    }

    func setOnDeviceMode(_ enabled: Bool) {
        useOnDevice = enabled
        settings.useOnDevice = enabled
        refreshHealth()
    }

    func refreshHealth() {
        healthError = nil
        if useOnDevice {
            let path = selectedZimPath
            guard !path.isEmpty else { health = nil; healthError = "Select a local ZIM file"; return }
            onDeviceBusy = true
            Task {
                let result = await Task.detached { [localEngine] in try await localEngine.health(path: path) }.result
                self.onDeviceBusy = false
                switch result {
                case .success(let value): self.health = value
                case .failure(let error): self.health = nil; self.healthError = error.localizedDescription
                }
            }
        } else {
            let base = baseURL
            Task {
                do { self.health = try await api.health(baseURL: base) }
                catch { self.health = nil; self.healthError = error.localizedDescription }
            }
        }
    }

    func refreshSavedChats() { savedChats = store.list() }

    func saveCurrentChat() {
        guard !messages.isEmpty else { return }
        let title = messages.first(where: { $0.role == .user })?.text.prefix(80).trimmingCharacters(in: .whitespacesAndNewlines)
        let saved = SavedChat(
            title: (title?.isEmpty == false ? String(title!) : "Saved chat"),
            baseURL: settings.baseURL,
            archiveTitle: health?.archive.title ?? "",
            messages: messages.map { SavedMessage(role: $0.role.rawValue, text: $0.text, answer: $0.answer, error: $0.error) }
        )
        store.save(saved)
        refreshSavedChats()
    }

    func loadChat(_ chat: SavedChat) {
        messages = chat.messages.map { m in
            ChatMessage(id: next(), role: ChatRole(rawValue: m.role) ?? .assistant, text: m.text, answer: m.answer, error: m.error)
        }
    }

    func deleteChat(id: String) { store.delete(id: id); refreshSavedChats() }
    func newChat() { messages.removeAll() }

    func sendQuestion(_ question: String? = nil) {
        let q = (question ?? input).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !isSending else { return }
        input = ""
        messages.append(ChatMessage(id: next(), role: .user, text: q))
        isSending = true
        let onDevice = useOnDevice
        let base = baseURL
        let zimPath = selectedZimPath
        Task {
            do {
                let answer: AskResponse
                if onDevice {
                    guard !zimPath.isEmpty else { throw OnDeviceZimEngine.EngineError.message("Select a local ZIM file in Settings") }
                    answer = try await Task.detached { [localEngine] in try await localEngine.ask(path: zimPath, query: q) }.value
                } else {
                    answer = try await api.ask(baseURL: base, query: q)
                }
                self.messages.append(ChatMessage(id: self.next(), role: .assistant, text: q, answer: answer))
            } catch {
                self.messages.append(ChatMessage(id: self.next(), role: .assistant, text: q, error: error.localizedDescription))
            }
            self.isSending = false
        }
    }

    func openReader(pathOrURL: String) {
        if useOnDevice {
            readerTarget = .local(pathOrURL)
        } else {
            let resolved = AppURL.resolve(baseURL: baseURL, pathOrURL: pathOrURL)
            if let url = URL(string: resolved) { readerTarget = .remote(url) }
        }
    }
    func closeReader() { readerTarget = nil }
    func resolve(_ pathOrURL: String) -> String { useOnDevice ? pathOrURL : AppURL.resolve(baseURL: baseURL, pathOrURL: pathOrURL) }
    func resolveURL(_ pathOrURL: String) -> URL? { URL(string: resolve(pathOrURL)) }

    private func next() -> Int64 { nextID += 1; return nextID }
}

enum ReaderTarget: Identifiable, Hashable {
    case remote(URL)
    case local(String)
    var id: String {
        switch self {
        case .remote(let url): return "remote:\(url.absoluteString)"
        case .local(let value): return "local:\(value)"
        }
    }
}
