import Foundation
import Combine

final class AppSettings: ObservableObject {
    private let defaults: UserDefaults

    @Published var baseURL: String { didSet { defaults.set(Self.normalizeBaseURL(baseURL), forKey: Keys.baseURL) } }
    @Published var selectedZimName: String { didSet { defaults.set(selectedZimName, forKey: Keys.zimName) } }
    @Published var selectedZimPath: String { didSet { defaults.set(selectedZimPath, forKey: Keys.zimPath) } }
    @Published var useOnDevice: Bool { didSet { defaults.set(useOnDevice, forKey: Keys.useOnDevice) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let raw = defaults.string(forKey: Keys.baseURL) ?? Self.defaultBaseURL
        self.baseURL = Self.normalizeBaseURL(raw)
        self.selectedZimName = defaults.string(forKey: Keys.zimName) ?? ""
        self.selectedZimPath = defaults.string(forKey: Keys.zimPath) ?? ""
        self.useOnDevice = defaults.object(forKey: Keys.useOnDevice) as? Bool ?? false
    }

    func selectZim(name: String, path: String) { selectedZimName = name; selectedZimPath = path }
    func clearZim() { selectedZimName = ""; selectedZimPath = "" }

    static func normalizeBaseURL(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if trimmed.isEmpty { return defaultBaseURL }
        let withScheme = (trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://")) ? trimmed : "http://\(trimmed)"
        if let range = withScheme.range(of: #"^https?://[^/\s]+"#, options: .regularExpression) {
            return String(withScheme[range]).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        }
        return withScheme
    }

    private enum Keys {
        static let baseURL = "base_url"; static let zimName = "zim_name"; static let zimPath = "zim_path"; static let useOnDevice = "use_on_device"
    }

    static let defaultBaseURL = "http://127.0.0.1:8080"
}
