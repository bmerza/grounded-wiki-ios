import SwiftUI

struct RootView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var chatStore: ChatStore
    @StateObject private var vm: ChatViewModel
    @State private var showSettings = false
    @State private var showAbout = false
    @State private var showSaved = false
    @State private var notice: String?

    init(settings: AppSettings, chatStore: ChatStore, engine: OnDeviceZimEngine) {
        self.settings = settings
        self.chatStore = chatStore
        _vm = StateObject(wrappedValue: ChatViewModel(settings: settings, store: chatStore, localEngine: engine))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statusBar
                Divider()
                ChatScreen(vm: vm)
            }
            .navigationTitle("Grounded Wiki")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Reconnect") { vm.refreshHealth() }
                        Button("Settings") { showSettings = true }
                        Button("About") { showAbout = true }
                    } label: { Image(systemName: "ellipsis.circle") }
                }
            }
            .safeAreaInset(edge: .bottom) { bottomBar }
            .sheet(isPresented: $showSettings) { SettingsView(vm: vm) }
            .sheet(isPresented: $showAbout) { AboutView() }
            .sheet(isPresented: $showSaved) { SavedChatsView(vm: vm) }
            .sheet(item: $vm.readerTarget) { target in ReaderSheet(target: target, vm: vm) }
            .alert("Notice", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
                Button("OK", role: .cancel) { notice = nil }
            } message: { Text(notice ?? "") }
        }
    }

    private var statusBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(statusText).font(.footnote).foregroundStyle(.secondary).lineLimit(1)
                if vm.useOnDevice {
                    Text(vm.selectedZimName.isEmpty ? "No local ZIM selected" : "Local ZIM: \(vm.selectedZimName)")
                        .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer()
            if vm.isSending || vm.onDeviceBusy { ProgressView().controlSize(.small) }
        }
        .padding(.horizontal).padding(.vertical, 8)
        .background(Color(.systemGroupedBackground))
    }

    private var statusText: String {
        if let health = vm.health { return "Connected · \(health.archive.title.isEmpty ? "archive" : health.archive.title)" }
        if vm.onDeviceBusy { return "Preparing local ZIM…" }
        if let err = vm.healthError { return err }
        return "Checking connection…"
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            barButton("Chat", "bubble.left.and.bubble.right") { }
            barButton("New", "plus.message") { vm.newChat() }
            barButton("Save", "bookmark") {
                if vm.messages.isEmpty { notice = "No messages to save" } else { vm.saveCurrentChat(); notice = "Chat saved" }
            }
            barButton("Saved", "bookmarks") { vm.refreshSavedChats(); showSaved = true }
        }
        .padding(.top, 6).padding(.bottom, 4)
        .background(.ultraThinMaterial)
        .overlay(Divider(), alignment: .top)
    }

    private func barButton(_ title: String, _ system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) { Image(systemName: system).font(.system(size: 16, weight: .semibold)); Text(title).font(.caption2) }
                .frame(maxWidth: .infinity).padding(.vertical, 6).foregroundStyle(.secondary)
        }.buttonStyle(.plain)
    }
}
