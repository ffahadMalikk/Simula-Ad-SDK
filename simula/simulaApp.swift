//
//  simulaApp.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//

import Foundation
import SwiftUI

@main
struct simulaApp: App {
    
    @State private var provider = MiniGameProvider(
        config: .init(charName: "Maya", charID: "char-123",
                      charImage: URL(string: "https://…"), apiKey: Constants.API_KEY )
    )
    
    var body: some Scene {
        WindowGroup {
            ContentView().environment(provider)
        }
    }
}
