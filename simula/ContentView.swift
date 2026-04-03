//
//  ContentView.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//

import SwiftUI



struct ContentView: View {
    // Pull provider from environment (set up in App entry point above)
    @Environment(MiniGameProvider.self) private var provider
 
    @State private var isMenuOpen = false
    @State private var messages: [ChatMessage] = ChatMessage.sampleThread
 
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // ── Chat UI ──────────────────────────────────────────────
                chatList
 
                // ── MiniGameMenuView overlay ─────────────────────────────
                MiniGameMenuView(
                    isOpen: isMenuOpen,
                    onClose: { isMenuOpen = false },
                    charName: "Maya",
                    charImage: URL(string: "https://picsum.photos/seed/maya/100/100")
                )
            }
            .navigationTitle("Maya")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .safeAreaInset(edge: .bottom) { inputBar }
        }
    }
 
    // MARK: Chat list
 
    private var chatList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { msg in
                        ChatBubble(message: msg)
                            .id(msg.id)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .onChange(of: messages.count) { _, _ in
                if let last = messages.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
        }
        .background(Color(.systemGroupedBackground))
    }
 
    // MARK: Input bar
 
    private var inputBar: some View {
        HStack(spacing: 10) {
            // 🎮 Game button
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isMenuOpen.toggle()
                }
            } label: {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(isMenuOpen ? .purple : .secondary)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle().fill(Color(.secondarySystemGroupedBackground))
                    )
            }
            .accessibilityLabel(isMenuOpen ? "Close game menu" : "Open game menu")
 
            Text("Message Maya…")
                .foregroundStyle(.secondary)
                .font(.system(size: 15))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(Color(.secondarySystemGroupedBackground))
                )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }
 
    // MARK: Toolbar
 
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            HStack(spacing: 8) {
                AsyncImage(url: URL(string: "https://picsum.photos/seed/maya/100/100")) { phase in
                    if let img = phase.image {
                        img.resizable().scaledToFill()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundStyle(.purple)
                    }
                }
                .frame(width: 32, height: 32)
                .clipShape(Circle())
 
                VStack(alignment: .leading, spacing: 0) {
                    Text("Maya")
                        .font(.system(size: 15, weight: .semibold))
                    Text("Online")
                        .font(.system(size: 11))
                        .foregroundStyle(.green)
                }
            }
        }
    }
}
 
// MARK: - ChatBubble
 
struct ChatBubble: View {
    let message: ChatMessage
 
    var body: some View {
        HStack {
            if message.isUser { Spacer(minLength: 50) }
            Text(message.text)
                .font(.system(size: 15))
                .foregroundStyle(message.isUser ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    message.isUser
                        ? AnyShapeStyle(Color.purple)
                        : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            if !message.isUser { Spacer(minLength: 50) }
        }
    }
}
 
// MARK: - ChatMessage
 
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
 
    static let sampleThread: [ChatMessage] = [
        .init(text: "Hi! I'm Maya 👋 Want to play a mini game together?", isUser: false),
        .init(text: "Sure, what games are available?",                      isUser: true),
        .init(text: "Tap the 🎮 button below to browse all the games!",    isUser: false),
        .init(text: "Cool, opening the menu now!",                          isUser: true),
    ]
}
 
// MARK: - Preview
 
#Preview {
    ContentView()
        .environment(
            MiniGameProvider.preview(state: .loaded(MiniGame.mocks))
        )
}
