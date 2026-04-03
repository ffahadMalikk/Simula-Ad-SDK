// MiniGameMenuView.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//



import SwiftUI

// MARK: - MiniGameMenuView

public struct MiniGameMenuView: View {

    // MARK: Props
    public let isOpen: Bool
    public let onClose: () -> Void
    public let charName: String
    public let charImage: URL?

    // MARK: Environment
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(MiniGameProvider.self) private var provider

    // MARK: State
    @State private var selectedGame: MiniGame? = nil

    // MARK: Init
    public init(
        isOpen: Bool,
        onClose: @escaping () -> Void,
        charName: String,
        charImage: URL? = nil
    ) {
        self.isOpen    = isOpen
        self.onClose   = onClose
        self.charName  = charName
        self.charImage = charImage
    }

    // MARK: Body

    public var body: some View {
        Color.clear
            .fullScreenCover(isPresented: .init(
                get: { isOpen },
                set: { if !$0 { onClose() } }
            )) {
                fullScreenContent
                    .environment(provider)  // pass provider into the cover
            }
            .onChange(of: isOpen) { _, open in
                if open, case .idle = provider.loadState {
                    provider.fetchGames()
                }
            }
    }

    // MARK: Full-screen content

    private var fullScreenContent: some View {
        ZStack(alignment: .top) {
            // Background
            Color(.black)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Divider()
                contentArea
                    .frame(maxHeight: .infinity)
            }
        }
        .sheet(item: $selectedGame) { game in
            GameWebView(game: game)
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            // Character avatar
            AsyncImage(url: charImage) { phase in
                if let img = phase.image {
                    img.resizable().scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(charName)'s Game Room")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                Text("Pick a game to play!")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .foregroundColor(.white)
                    
            }
            

            Spacer()

            // Close button — always visible, prominent
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
                    .background(Color(.tertiarySystemFill), in: Circle())
            }
            .accessibilityLabel("Close")
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 14)
    }

    // MARK: Content area (switches on load state)

    @ViewBuilder
    private var contentArea: some View {
        switch provider.loadState {
        case .idle, .loading:
            loadingView
        case .empty:
            emptyView
        case .error(let msg):
            errorView(msg)
        case .loaded(let games):
            if isRegular {
                gridLayout(games: games)
            } else {
                carouselLayout(games: games)
            }
        }
    }

    // MARK: Grid — iPad, paged 2×2 (4 games per page, swipe between pages)

    private func gridLayout(games: [MiniGame]) -> some View {
        // Chunk games into pages of 4
        let pages = stride(from: 0, to: games.count, by: 4).map {
            Array(games[$0 ..< min($0 + 4, games.count)])
        }

        return GeometryReader { geo in
            let padding: CGFloat = 32
            let spacing: CGFloat = 16
            let cardW = (geo.size.width - padding * 2 - spacing * 3) / 4
            let cardH = cardW * 4   // 4:16 aspect per card

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { _, page in
                        // Each page is exactly the screen width
                        LazyVGrid(
                            columns: [
                                GridItem(.fixed(cardW), spacing: spacing),
                                GridItem(.fixed(cardW), spacing: spacing),
                                GridItem(.fixed(cardW), spacing: spacing),
                                GridItem(.fixed(cardW), spacing: spacing)
                            ],
                            spacing: spacing
                        ) {
                            ForEach(page) { game in
                                MiniGameCardView(game: game) { selectedGame = game }
                                    .frame(height: cardH)
                            }
                        }
                        .padding(.horizontal, padding)
                        .frame(width: geo.size.width)  // pin each page to full width
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .frame(maxHeight: .infinity)
        }
    }

    // MARK: Carousel — iPhone, peek on both sides

    private func carouselLayout(games: [MiniGame]) -> some View {
        GeometryReader { geo in
            let screenW: CGFloat  = geo.size.width
            let cardW: CGFloat    = screenW * 0.82
            let cardH: CGFloat    = screenW * 4
            let sideInset: CGFloat = (screenW - cardW) / 2  // centres first card, reveals peek

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(games) { game in
                        MiniGameCardView(game: game) { selectedGame = game }
                            .frame(width: cardW)
                            .scrollTransition { content, phase in
                                // Subtle scale-down for off-centre cards
                                content.scaleEffect(
                                    y: phase.isIdentity ? 1.0 : 0.94
                                )
                            }
                    }
                }
                // Leading inset centres first card; trailing mirrors it
                .scrollTargetLayout()
                .padding(.horizontal, sideInset)
                .padding(.vertical, 20)
            }
            .scrollTargetBehavior(.viewAligned)
            .frame(maxHeight: .infinity)
        }
    }

    // MARK: State views

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView().scaleEffect(1.4)
            Text("Loading games…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 14) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No games available right now")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text("Something went wrong")
                    .font(.headline)
            }

            ScrollView {
                Text(message)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 140)
            .padding(10)
            .background(Color(.systemFill), in: RoundedRectangle(cornerRadius: 8))

            if !provider.debugLog.isEmpty {
                Text("Debug log:")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                ScrollView {
                    Text(provider.debugLog)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 100)
                .padding(8)
                .background(Color(.systemFill), in: RoundedRectangle(cornerRadius: 8))
            }

            Button("Try Again") { provider.fetchGames() }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    // MARK: Helpers

    private var isRegular: Bool { horizontalSizeClass == .regular }
}

// MARK: - GameWebView

struct GameWebView: View {
    let game: MiniGame
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)
                Text(game.name)
                    .font(.title2.bold())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle(game.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("iPhone — Fullscreen") {
    ContentPreviewWrapper()
}

private struct ContentPreviewWrapper: View {
    @State private var open = true
    var body: some View {
        Button("Open Menu") { open = true }
            .environment(MiniGameProvider.preview())
            .overlay {
                MiniGameMenuView(isOpen: open, onClose: { open = false }, charName: "Maya")
                    .environment(MiniGameProvider.preview())
            }
    }
}

#Preview("iPad Grid") {
    ContentPreviewWrapper()
        .environment(\.horizontalSizeClass, .regular)
        .environment(MiniGameProvider.preview())
}
