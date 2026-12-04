//
//  SettingsParts.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct SettingsIcon: View {
    let symbol: String
    let color: Color
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Image(systemName: symbol)
            .foregroundStyle(color)
            .frame(width: 30, height: 30)
            .background(color.opacity(colorScheme == .dark ? 0.30 : 0.16),
                        in: RoundedRectangle(cornerRadius: 8))
    }
}

struct SettingsTile: ViewModifier {
    let color: Color
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .background(colorScheme == .dark ? Color.white.opacity(0.08) : color.opacity(0.10),
                        in: RoundedRectangle(cornerRadius: 16))
    }
}

extension View {
    func settingsTile(_ color: Color) -> some View {
        modifier(SettingsTile(color: color))
    }
}

/// Colours of lab.madebysur.com, used for the About tile in dark mode.
enum Lab {
    static let navy = Color(hex: "#1C2230")      // page background
    static let card = Color(hex: "#252C3D")      // cards
    static let badge = Color(hex: "#333B50")     // "lab_" badge background
    static let badgeText = Color(hex: "#C8D2EA") // "lab_" badge text
    static let text = Color(hex: "#E8EBF2")      // main text
    static let muted = Color(hex: "#9AA3B8")     // secondary text
    static let accent = Color(hex: "#9DB4E6")    // logo blue
}
