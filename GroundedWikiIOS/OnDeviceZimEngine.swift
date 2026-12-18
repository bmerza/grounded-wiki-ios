import Foundation

/// Mirrors Android OnDeviceZimEngine API shape.
/// Native Kiwix/libzim iOS querying is not bundled in this repo build; server mode is fully supported.
/// This keeps mode/file selection behavior explicit and truthful.
final class OnDeviceZimEngine {
    struct OpenedArchive {
        let path: String
        let name: String
        let fileSize: Int64
    }

    func open(path: String) throws -> OpenedArchive {
        let normalized = Self.normalizePath(path)
        guard !normalized.isEmpty else { throw EngineError.message("Select a local ZIM file") }
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: normalized, isDirectory: &isDir), !isDir.boolValue else {
            throw EngineError.message("ZIM file not found at \(normalized)")
        }
        guard normalized.lowercased().hasSuffix(".zim") else {
            throw EngineError.message("Selected file is not a .zim archive")
        }
        let attrs = try fm.attributesOfItem(atPath: normalized)
        let size = (attrs[.size] as? NSNumber)?.int64Value ?? 0
        return OpenedArchive(path: normalized, name: URL(fileURLWithPath: normalized).lastPathComponent, fileSize: size)
    }

    func health(path: String) async throws -> HealthResponse {
        let archive = try open(path: path)
        let info = ArchiveInfo(
            name: archive.name, title: archive.name, path: archive.path,
            uuid: "", flavour: "local-zim", language: "en", snapshotDate: "",
            entryCount: 0, articleCount: 0, mediaCount: 0,
            hasFulltextIndex: false, hasTitleIndex: false
        )
        return HealthResponse(status: "selected", service: "grounded-wiki-ios-on-device", archive: info, cache: HealthCache())
    }

    func ask(path: String, query: String, limit: Int = 3) async throws -> AskResponse {
        _ = try open(path: path)
        _ = limit
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return AskResponse(query: query, refused: true, reason: "Question is empty.", units: [], nearby: [])
        }
        throw EngineError.message(
            "On-device ZIM query is not available in this iOS build yet (native Kiwix/libzim iOS integration required). " +
            "Use Server mode to get grounded answers now, or add a libzim iOS binding for local querying."
        )
    }

    static func normalizePath(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("file://"), let url = URL(string: trimmed) { return url.path }
        return trimmed
    }

    enum EngineError: LocalizedError {
        case message(String)
        var errorDescription: String? { if case .message(let m) = self { return m }; return nil }
    }
}
