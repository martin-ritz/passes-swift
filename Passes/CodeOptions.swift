//
//  CodeOptions.swift
//  Passes
//
//  Created by Martin Ritz on 06.12.2026.
//

import Foundation

struct CodeOption: Identifiable {
    let id: String
    let label: String
    let symbol: String
    let hint: String

    static let all: [CodeOption] = [
        CodeOption(id: "aztec",   label: "Aztec",    symbol: "square.grid.3x3",     hint: String(localized: "Train and some plane tickets")),
        CodeOption(id: "code128", label: "Code 128", symbol: "barcode",             hint: String(localized: "Passes and tickets, letters allowed")),
        CodeOption(id: "ean13",   label: "EAN-13",   symbol: "barcode",             hint: String(localized: "Most store passes, 13 digits")),
        CodeOption(id: "pdf417",  label: "PDF417",   symbol: "rectangle.split.3x1", hint: String(localized: "Boarding passes")),
        CodeOption(id: "qr",      label: "QR",       symbol: "qrcode",              hint: String(localized: "App passes and event tickets"))
    ].sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }

    static func label(for id: String) -> String? {
        all.first { $0.id == id }?.label
    }
}
