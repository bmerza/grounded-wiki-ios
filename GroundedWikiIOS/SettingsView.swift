import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var vm: ChatViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showImporter = false
    @State private var localPath = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Mode") {
                    Toggle("Use on-device ZIM mode", isOn: Binding(get: { vm.useOnDevice }, set: { vm.setOnDeviceMode($0) }))
                    Text("Server mode calls a running Grounded Wiki backend. On-device mode selects a local ZIM file on this device.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Server") {
                    TextField("Base URL", text: Binding(get: { vm.baseURL }, set: { vm.updateBaseURL($0) }))
                        .textInputAutocapitalization(.never).keyboardType(.URL).autocorrectionDisabled()
                    Button("Save & reconnect") { vm.saveBaseURL() }
                    Text("iOS simulator default: http://127.0.0.1:8080. On a physical device use your computer's LAN address.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("On-device ZIM") {
                    if vm.selectedZimName.isEmpty {
                        Text("No ZIM selected").foregroundStyle(.secondary)
                    } else {
                        Text(vm.selectedZimName)
                        Text(vm.selectedZimPath).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                    }
                    Button("Pick ZIM file") { showImporter = true }
                    if !vm.selectedZimName.isEmpty {
                        Button("Clear selected ZIM", role: .destructive) { vm.clearZim() }
                    }
                    TextField("Or enter local ZIM path", text: $localPath)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Use local path") {
                        let value = localPath.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !value.isEmpty else { return }
                        vm.useLocalPath(value)
                    }
                    Text("Local ZIM answering requires native Kiwix/libzim iOS integration. This build includes file selection/mode parity and full server-mode functionality.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [UTType(filenameExtension: "zim") ?? .data], allowsMultipleSelection: false) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    let accessed = url.startAccessingSecurityScopedResource()
                    defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
                    let dest = docs?.appendingPathComponent(url.lastPathComponent)
                    if let dest {
                        do {
                            if FileManager.default.fileExists(atPath: dest.path) { try FileManager.default.removeItem(at: dest) }
                            try FileManager.default.copyItem(at: url, to: dest)
                            vm.selectZim(name: dest.lastPathComponent, path: dest.path)
                        } catch {
                            vm.selectZim(name: url.lastPathComponent, path: url.path)
                        }
                    } else {
                        vm.selectZim(name: url.lastPathComponent, path: url.path)
                    }
                case .failure:
                    break
                }
            }
        }
    }
}
