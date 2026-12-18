import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case badResponse(Int, String)
    case transport(String)
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid server URL"
        case .badResponse(let code, let message): return message.isEmpty ? "Request failed (\(code))" : message
        case .transport(let message): return message
        }
    }
}

final class GroundedWikiAPI {
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    init(session: URLSession = .shared) { self.session = session }

    func ask(baseURL: String, query: String, limit: Int = 3) async throws -> AskResponse {
        let url = try makeURL(baseURL: baseURL, path: "/api/ask")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(AskRequest(query: query, limit: limit))
        return try await send(request)
    }

    func health(baseURL: String) async throws -> HealthResponse {
        let url = try makeURL(baseURL: baseURL, path: "/api/health")
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return try await send(request)
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        do { (data, response) = try await session.data(for: request) }
        catch { throw APIError.transport(error.localizedDescription) }
        guard let http = response as? HTTPURLResponse else { throw APIError.transport("No HTTP response") }
        guard (200..<300).contains(http.statusCode) else {
            let message = (try? decoder.decode(APIErrorBody.self, from: data))?.error?.message ?? ""
            throw APIError.badResponse(http.statusCode, message)
        }
        return try decoder.decode(T.self, from: data)
    }

    private func makeURL(baseURL: String, path: String) throws -> URL {
        let base = AppSettings.normalizeBaseURL(baseURL)
        guard let url = URL(string: base + path) else { throw APIError.invalidURL }
        return url
    }
}

enum AppURL {
    static func resolve(baseURL: String, pathOrURL: String) -> String {
        if pathOrURL.hasPrefix("http://") || pathOrURL.hasPrefix("https://") { return pathOrURL }
        let base = AppSettings.normalizeBaseURL(baseURL)
        return pathOrURL.hasPrefix("/") ? base + pathOrURL : base + "/" + pathOrURL
    }
}
