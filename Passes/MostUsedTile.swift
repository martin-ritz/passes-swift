//
//  MostUsedTile.swift
//  Passes
//
//  Created by Martin Ritz on 27.11.2026.
//

import SwiftUI

struct MostUsedTile: View {
    let card: Pass
    var onInfo: (() -> Void)? = nil
    @Environment(\.colorScheme) private var colorScheme

    private var cardColor: Color {
        Color(hex: card.colorHex)
    }

    private var opensThisWeek: Int {
        card.opens(since: Date().addingTimeInterval(-7 * 24 * 60 * 60))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Most used")
                    .font(.appCaption)
                    .foregroundStyle(cardColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(cardColor.opacity(0.16), in: Capsule())
                Spacer()
                if opensThisWeek > 0 {
                    Text("Opened \(opensThisWeek)× in the last 7 days")
                        .font(.appCaption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 12) {
                if !card.iconName.isEmpty {
                    Image(systemName: card.iconName)
                        .foregroundStyle(cardColor)
                        .frame(width: 36, height: 36)
                        .background(cardColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                }
                Text(card.storeName)
                    .font(.appDisplay)
            }
            .padding(.top, 50)

            HStack {
                Label("Tap to scan", systemImage: "barcode.viewfinder")
                    .font(.appCaption)
                    .foregroundStyle(cardColor)
                Spacer()
                if let onInfo {
                    Button("Details", systemImage: "info.circle") {
                        onInfo()
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
                }
            }
            .padding(.vertical, -12)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor.opacity(colorScheme == .dark ? 0.24 : 0.10),
                    in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview("Light") {
    MostUsedTile(card: Pass.samples[0], onInfo: {})
        .padding()
}

#Preview("Dark") {
    MostUsedTile(card: Pass.samples[0], onInfo: {})
        .padding()
        .preferredColorScheme(.dark)
}
