//
//  ScreenBrightness.swift
//  Passes
//
//  Created by Martin Ritz on 07.12.2026.
//

import UIKit

/// Turns the screen up for scanning and puts the user's own brightness back.
/// Every pass screen gets its own ticket. The brightness goes back only
/// when the last pass screen is gone, so a closing screen can't
/// dim a screen that just opened.
@MainActor
enum ScreenBrightness {
    private static var saved: CGFloat?
    private static var openScreens: Set<UUID> = []

    private static var screen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .screen
    }

    /// Full brightness. Remembers the user's brightness only if we don't have it yet.
    static func boost(for id: UUID) {
        guard let screen else { return }
        openScreens.insert(id)
        if saved == nil {
            saved = screen.brightness
        }
        screen.brightness = 1
    }

    /// Puts the user's brightness back but keeps remembering it (app went to the background).
    static func restore() {
        guard let screen, let saved else { return }
        screen.brightness = saved
    }

    /// A pass screen closed. Put the brightness back only if no other pass screen is open.
    static func finish(for id: UUID) {
        openScreens.remove(id)
        guard openScreens.isEmpty else { return }
        restore()
        saved = nil
    }
}
