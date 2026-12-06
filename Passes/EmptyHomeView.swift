//
//  EmptyHomeView.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI

struct EmptyHomeView: View {
    var onAdd: () -> Void = {}
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            tile
            ideas
        }
        .padding(20)
    }

    // The blue "Get started" tile
    private var tile: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Getting started")
                .font(.appCaptionBold)
                .foregroundStyle(Color.appBlue)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.appBlue.opacity(0.16), in: Capsule())

            MiniPassView()
                .scaleEffect(0.8)
                .frame(maxWidth: .infinity)
                .frame(height: 170)
                .padding(.bottom, 32)

            Text("Add your first pass")
                .font(.appDisplay)
                .foregroundStyle(Color.appBlue)

            Text("Scan or type in the code from a pass, ticket or loyalty card.")
                .font(.appBody)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onAdd) {
                Label("Add a pass", systemImage: "plus")
                    .font(.appHeadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .padding(.top, 6)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appBlue.opacity(colorScheme == .dark ? 0.24 : 0.10),
                    in: RoundedRectangle(cornerRadius: 18))
    }

    // "Ideas to start with" and the two rows
    private var ideas: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ideas to start with")
                .font(.appSubheadlineBold)
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            ideaRow(symbol: "cart", color: Color(hex: "#60a35c"),
                    title: String(localized: "Supermarket card"), subtitle: String(localized: "The one you use every week"))
            ideaRow(symbol: "cup.and.heat.waves", color: Color(hex: "#b2764d"),
                    title: String(localized: "Coffee shop rewards"), subtitle: String(localized: "Never forget it at home again"))
            ideaRow(symbol: "figure.strengthtraining.traditional", color: Color(hex: "#2f7dd0"),
                    title: String(localized: "Gym membership"), subtitle: String(localized: "Check in without digging through your bag"))
        }
    }

    private func ideaRow(symbol: String, color: Color, title: String, subtitle: String) -> some View {
        Button(action: onAdd) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appBodyMedium)
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.appFootnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    EmptyHomeView()
}
