import Foundation
import Security

@MainActor
final class PlanUsageLoader: ObservableObject {
    @Published var usage: PlanUsageResponse?
    @Published var profile: ProfileResponse?
    @Published var error: String?
    @Published var isLoading = false

    private var refreshTimer: Timer?

    init() {
        Task { await refresh() }
        startAutoRefresh()
    }

    func refresh() async {
        guard let token = Self.getOAuthToken() else {
            error = "No OAuth token. Log in with Claude Code first."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            async let usageReq = Self.fetchUsage(token: token)
            async let profileReq = Self.fetchProfile(token: token)
            let (u, p) = try await (usageReq, profileReq)
            usage = u
            profile = p
            error = nil
        } catch {
            self.error = "API error: \(error.localizedDescription)"
        }
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refresh()
            }
        }
    }

    // MARK: - Keychain

    private static func getOAuthToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "Claude Code-credentials",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }

        struct Creds: Codable {
            struct OAuth: Codable { let accessToken: String }
            let claudeAiOauth: OAuth?
        }

        return (try? JSONDecoder().decode(Creds.self, from: data))?.claudeAiOauth?.accessToken
    }

    // MARK: - API

    private static let baseURL = "https://api.anthropic.com/api/oauth"

    private static func makeRequest(path: String, token: String) -> URLRequest {
        var request = URLRequest(url: URL(string: "\(baseURL)/\(path)")!)
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.addValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")
        return request
    }

    private static func fetchUsage(token: String) async throws -> PlanUsageResponse {
        let (data, _) = try await URLSession.shared.data(for: makeRequest(path: "usage", token: token))
        return try JSONDecoder().decode(PlanUsageResponse.self, from: data)
    }

    private static func fetchProfile(token: String) async throws -> ProfileResponse {
        let (data, _) = try await URLSession.shared.data(for: makeRequest(path: "profile", token: token))
        return try JSONDecoder().decode(ProfileResponse.self, from: data)
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
