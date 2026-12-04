//
//  Color+Hex.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.replacingOccurrences(of: "#", with: "")
        let value = Int(cleaned, radix: 16) ?? 0
        
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
                          
                          self.init(red: red, green: green, blue: blue)
    }
    
    func toHex() -> String {
        let ui = UIColor(self)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        ui.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        let r = Int(min(max(red, 0), 1) * 255)
        let g = Int(min(max(green, 0), 1) * 255)
        let b = Int(min(max(blue, 0), 1) * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

extension Color {
    static let appBlue = Color("AccentColor")
    static let appRed = Color(hex: "#B42318")
}
