// MiniGameProvider.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//

import Foundation
import Observation


// MARK: - MiniGameProvider

@Observable
public final class MiniGameProvider {

    // MARK: Public state
    public private(set) var loadState: MiniGameLoadState = .idle
    public private(set) var games: [MiniGame] = []
    public private(set) var menuId: String = ""
    public private(set) var sessionId: String?
    public private(set) var debugLog: String = ""

    // MARK: Private
    private let config: MiniGameMenuConfig
    private let session: URLSession
    private var fetchTask: Task<Void, Never>?

    // MARK: Init
    public init(config: MiniGameMenuConfig, session: URLSession = .shared) {
        self.config  = config
        self.session = session
    }

    // MARK: Public API

    /// Call this once when the menu opens. Runs session creation then catalog fetch.
    public func fetchGames() {
        fetchTask?.cancel()
        fetchTask = Task { [weak self] in
            await self?.performFetch()
        }
    }

    // MARK: Private pipeline

    @MainActor
    private func performFetch() async {
        loadState = .loading
        debugLog  = ""

        do {
            // ── Step 1: Create session ─────────────────────────────────
            let sid = try await createSession()
            self.sessionId = sid
            log("✓ Session: \(sid)")

            // ── Step 2: Fetch catalog ──────────────────────────────────
            let (id, fetchedGames) = try await fetchCatalog()
            self.menuId = id
            self.games  = fetchedGames
            loadState   = fetchedGames.isEmpty ? .empty : .loaded(fetchedGames)
            log("✓ Catalog: \(fetchedGames.count) game(s), menu_id=\(id)")

        } catch is CancellationError {
            return
        } catch {
            log("✗ \(error.localizedDescription)")
            loadState = .error(error.localizedDescription + "\n\n" + debugLog)
        }
    }

    // MARK: Step 1 — Session creation

    private func createSession() async throws -> String {
        var components = URLComponents(string: "\(Constants.API_BASE_URL)/session/create")!
        var queryItems: [URLQueryItem] = []
        if config.devMode {
            queryItems.append(URLQueryItem(name: "devMode", value: "true"))
        }
        if let ppid = config.primaryUserID, !ppid.isEmpty {
            queryItems.append(URLQueryItem(name: "ppid", value: ppid))
        }
        if !queryItems.isEmpty { components.queryItems = queryItems }

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/json",        forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("1",                       forHTTPHeaderField: "ngrok-skip-browser-warning")
        request.httpBody = try? JSONSerialization.data(withJSONObject: [:])
        request.timeoutInterval = 15

        log("→ POST \(components.url!)")

        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        log("← HTTP \(status)")
        if let body = String(data: data, encoding: .utf8) { log("← \(body.prefix(300))") }

        if status == 401 {
            throw SimulaError.invalidAPIKey
        }
        guard (200..<300).contains(status) else {
            throw SimulaError.httpError(status)
        }

        let decoded = try JSONDecoder().decode(SessionResponse.self, from: data)
        guard !decoded.sessionId.isEmpty else {
            throw SimulaError.noSessionId
        }
        return decoded.sessionId
    }

    // MARK: Step 2 — Catalog fetch

    private func fetchCatalog() async throws -> (menuId: String, games: [MiniGame]) {
        var request = URLRequest(url: URL(string: "\(Constants.API_BASE_URL)/minigames/catalogv2")!)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("1",                forHTTPHeaderField: "ngrok-skip-browser-warning")
        request.timeoutInterval = 15

        log("→ GET \(Constants.API_BASE_URL)/minigames/catalogv2")

        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? -1
        log("← HTTP \(status)")
        if let body = String(data: data, encoding: .utf8) { log("← \(body.prefix(500))") }

        guard (200..<300).contains(status) else {
            throw SimulaError.httpError(status)
        }

        // Parse using the same multi-format logic as the React SDK
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        let menuId = json["menu_id"] as? String ?? ""
        let rawGames = extractGames(from: json)
        let games = rawGames.map { raw -> MiniGame in
            MiniGame(
                id:           raw["id"]           as? String ?? UUID().uuidString,
                name:         raw["name"]         as? String ?? "Game",
                iconUrl:      raw["icon"]         as? String,
                description:  raw["description"]  as? String ?? "",
                iconFallback: raw["iconFallback"]  as? String,
                gifCover:     raw["gif_cover"]    as? String
            )
        }
        return (menuId, games)
    }

    /// Mirrors the React SDK's multi-format extraction logic exactly.
    private func extractGames(from json: [String: Any]) -> [[String: Any]] {
        if let catalog = json["catalog"] {
            if let arr = catalog as? [[String: Any]] {
                return arr                                          // catalog is array
            } else if let obj = catalog as? [String: Any],
                      let data = obj["data"] as? [[String: Any]] {
                return data                                         // catalog.data
            }
        }
        return json["data"] as? [[String: Any]] ?? []              // fallback: data
    }

    // MARK: Logging

    private func log(_ line: String) {
        print("[SimulaSDK] \(line)")
        debugLog += line + "\n"
    }
}

// MARK: - Errors

enum SimulaError: LocalizedError {
    case invalidAPIKey
    case httpError(Int)
    case noSessionId

    var errorDescription: String? {
        switch self {
        case .invalidAPIKey: return "Invalid API key — check your dashboard."
        case .httpError(let c): return "Server error HTTP \(c)."
        case .noSessionId:   return "Session created but no sessionId returned."
        }
    }
}

// MARK: - Preview

public extension MiniGameProvider {
    static func preview(state: MiniGameLoadState = .loaded(MiniGame.mocks)) -> MiniGameProvider {
        let p = MiniGameProvider(config: .init(charName: "Maya", charID: "preview", apiKey: "preview"))
        p.loadState = state
        if case .loaded(let games) = state { p.games = games }
        return p
    }
}
