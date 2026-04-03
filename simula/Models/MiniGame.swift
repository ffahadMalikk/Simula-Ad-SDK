//  MiniGame.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//

import Foundation

public struct MiniGame: Identifiable, Decodable, Equatable {
    public let id: String
    public let name: String
    public let iconUrl: String?
    public let description: String
    public let iconFallback: String?
    public let gifCover: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case iconUrl      = "icon"
        case description
        case iconFallback
        case gifCover     = "gif_cover"
    }
}

// MARK: - API Response shapes

struct SessionResponse: Decodable {
    let sessionId: String
}

struct CatalogResponse: Decodable {
    let menuId: String
    let catalog: CatalogPayload?
    let data: [RawGame]?

    enum CodingKeys: String, CodingKey {
        case menuId  = "menu_id"
        case catalog
        case data
    }
}

struct CatalogPayload: Decodable {
    let data: [RawGame]?
   
}


struct RawGame: Decodable {
    let id: String
    let name: String
    let icon: String?
    let description: String?
    let iconFallback: String?
    let gifCover: String?

    enum CodingKeys: String, CodingKey {
        case id, name, icon, description, iconFallback
        case gifCover = "gif_cover"
    }

    var asMiniGame: MiniGame {
        MiniGame(
            id: id,
            name: name,
            iconUrl: icon,
            description: description ?? "",
            iconFallback: iconFallback,
            gifCover: gifCover
        )
    }
}

// MARK: - Load state

public enum MiniGameLoadState: Equatable {
    case idle
    case loading
    case loaded([MiniGame])
    case empty
    case error(String)

    public static func == (lhs: MiniGameLoadState, rhs: MiniGameLoadState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.empty, .empty): return true
        case (.loaded(let a), .loaded(let b)): return a == b
        case (.error(let a),  .error(let b)):  return a == b
        default: return false
        }
    }
}

// MARK: - Config

public struct MiniGameMenuConfig {
    public let charName: String
    public let charID: String
    public let charImage: URL?
    public let apiKey: String
    public let devMode: Bool
    public let primaryUserID: String?

    public init(
        charName: String,
        charID: String,
        charImage: URL? = nil,
        apiKey: String,
        devMode: Bool = false,
        primaryUserID: String? = nil
    ) {
        self.charName      = charName
        self.charID        = charID
        self.charImage     = charImage
        self.apiKey        = apiKey
        self.devMode       = devMode
        self.primaryUserID = primaryUserID
    }
}

// MARK: - Mock data

public extension MiniGame {
    static let mocks: [MiniGame] = (1...8).map { i in
        MiniGame(
            id: "game-\(i)",
            name: ["Word Blitz","Color Match","Trivia Rush","Puzzle Drop",
                   "Memory Flip","Speed Tap","Number Crunch","Star Quest"][i-1],
            iconUrl: "https://picsum.photos/seed/game\(i)/300/300",
            description: "A fun mini game experience.",
            iconFallback: nil,
            gifCover: nil
        )
    }
}

