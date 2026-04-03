// MiniGameCardView.swift
//  simula
//
//  Created by Fahad Malik on 03/04/2026.
//


import SwiftUI

struct MiniGameCardView: View {
    let game: MiniGame
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 0) {
                thumbnailSection
                infoSection
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(game.name)
        .accessibilityHint("Tap to play \(game.name)")
    }

    // MARK: Thumbnail — prefers gifCover, falls back to iconUrl, then placeholder

    private var thumbnailSection: some View {
        Group {
            if let urlStr = game.gifCover ?? game.iconUrl, let url = URL(string: urlStr) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        placeholder
                    default:
                        placeholder.overlay(ProgressView().tint(.white))
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3/2, contentMode: .fit)
        .clipped()
    }

    private var placeholder: some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [Color.purple.opacity(0.6), Color.indigo.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .aspectRatio(3/2, contentMode: .fit)
            .overlay(
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.5))
            )
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(game.name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
            if !game.description.isEmpty {
                Text(game.description)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

#Preview {
    HStack(spacing: 12) {
        MiniGameCardView(game: MiniGame.mocks[0])
        MiniGameCardView(game: MiniGame.mocks[1])
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
