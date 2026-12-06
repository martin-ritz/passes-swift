//
//  Barcodes.swift
//  Passes
//
//  Created by Martin Ritz on 06.12.2026.
//

import Foundation
import SwiftUI


//  Stripes for the linear codes iOS can't draw by itself: EAN-8, Code 39, Codabar.
//  true = black stripe, false = white. An empty list = this value can't be drawn.

enum Barcodes {

    // MARK: - EAN-8 (short store passes, 8 digits)

    static func isValidEAN8(_ value: String) -> Bool {
        value.count == 8 && value.allSatisfy { $0.isASCII && $0.isNumber }
    }

    static func ean8(_ value: String) -> [Bool] {
        guard isValidEAN8(value) else { return [] }
        let digits = value.compactMap { Int(String($0)) }

        // Same digit patterns as EAN-13 (left side L, right side R)
        let l = ["0001101", "0011001", "0010011", "0111101", "0100011",
                 "0110001", "0101111", "0111011", "0110111", "0001011"]
        let r = ["1110010", "1100110", "1101100", "1000010", "1011100",
                 "1001110", "1010000", "1000100", "1001000", "1110100"]

        var code = "101"                                   // start
        for i in 0..<4 { code += l[digits[i]] }            // first four digits
        code += "01010"                                    // middle
        for i in 4..<8 { code += r[digits[i]] }            // last four digits
        code += "101"                                      // end

        return code.map { $0 == "1" }
    }

    // MARK: - Code 39 (letters, digits, - . space $ / + %)

    // 9 elements per character: bar, gap, bar, gap … bar. n = narrow, w = wide.
    private static let code39Characters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. *$/+%")
    private static let code39Patterns: [String] = [
        "nnnwwnwnn", "wnnwnnnnw", "nnwwnnnnw", "wnwwnnnnn", "nnnwwnnnw",   // 0–4
        "wnnwwnnnn", "nnwwwnnnn", "nnnwnnwnw", "wnnwnnwnn", "nnwwnnwnn",   // 5–9
        "wnnnnwnnw", "nnwnnwnnw", "wnwnnwnnn", "nnnnwwnnw", "wnnnwwnnn",   // A–E
        "nnwnwwnnn", "nnnnnwwnw", "wnnnnwwnn", "nnwnnwwnn", "nnnnwwwnn",   // F–J
        "wnnnnnnww", "nnwnnnnww", "wnwnnnnwn", "nnnnwnnww", "wnnnwnnwn",   // K–O
        "nnwnwnnwn", "nnnnnnwww", "wnnnnnwwn", "nnwnnnwwn", "nnnnwnwwn",   // P–T
        "wwnnnnnnw", "nwwnnnnnw", "wwwnnnnnn", "nwnnwnnnw", "wwnnwnnnn",   // U–Y
        "nwwnwnnnn", "nwnnnnwnw", "wwnnnnwnn", "nwwnnnwnn", "nwnnwnwnn",   // Z - . space *
        "nwnwnwnnn", "nwnwnnnwn", "nwnnnwnwn", "nnnwnwnwn"                 // $ / + %
    ]
    private static let code39Table = Dictionary(uniqueKeysWithValues: zip(code39Characters, code39Patterns))

    static func isValidCode39(_ value: String) -> Bool {
        let upper = value.uppercased()
        return !upper.isEmpty && upper.allSatisfy { $0 != "*" && code39Table[$0] != nil }
    }

    static func code39(_ value: String) -> [Bool] {
        guard isValidCode39(value) else { return [] }
        let text = "*\(value.uppercased())*"          // * = start and stop
        return stripes(from: text.compactMap { code39Table[$0] })
    }

    // MARK: - Codabar (library passes: digits and - $ : / . +, start/stop A–D)

    // 7 elements per character: bar, gap, bar, gap, bar, gap, bar.
    private static let codabarCharacters = Array("0123456789-$:/.+ABCD")
    private static let codabarPatterns: [String] = [
        "nnnnnww", "nnnnwwn", "nnnwnnw", "wwnnnnn", "nnwnnwn",   // 0–4
        "wnnnnwn", "nwnnnnw", "nwnnwnn", "nwwnnnn", "wnnwnnn",   // 5–9
        "nnnwwnn", "nnwwnnn", "wnnnwnw", "wnwnnnw", "wnwnwnn",   // - $ : / .
        "nnwnwnw", "nnwwnwn", "nwnwnnw", "nnnwnww", "nnnwwwn"    // + A B C D
    ]
    private static let codabarTable = Dictionary(uniqueKeysWithValues: zip(codabarCharacters, codabarPatterns))

    private static let codabarEnds: Set<Character> = ["A", "B", "C", "D"]

    static func isValidCodabar(_ value: String) -> Bool {
        let upper = Array(value.uppercased())
        guard !upper.isEmpty else { return false }

        // Start/stop letters may be included (A40156B) or not (40156)
        var middle = upper[...]
        if upper.count >= 2, codabarEnds.contains(upper[0]), codabarEnds.contains(upper[upper.count - 1]) {
            middle = upper.dropFirst().dropLast()
        }
        return !middle.isEmpty && middle.allSatisfy { codabarTable[$0] != nil && !codabarEnds.contains($0) }
    }

    static func codabar(_ value: String) -> [Bool] {
        guard isValidCodabar(value) else { return [] }
        var text = Array(value.uppercased())
        let hasEnds = text.count >= 2 && codabarEnds.contains(text[0]) && codabarEnds.contains(text[text.count - 1])
        if !hasEnds {
            text.insert("A", at: 0)                    // no start/stop given: use A
            text.append("A")
        }
        return stripes(from: text.compactMap { codabarTable[$0] })
    }

    // MARK: - Shared

    /// Turns n/w patterns into stripes. Narrow = 1 stripe, wide = 3 stripes.
    /// Elements alternate black, white, black …; one narrow white gap between characters.
    private static func stripes(from patterns: [String]) -> [Bool] {
        var result: [Bool] = []
        for (index, pattern) in patterns.enumerated() {
            if index > 0 { result.append(false) }                 // gap between characters
            for (position, element) in pattern.enumerated() {
                let isBlack = position.isMultiple(of: 2)          // 0, 2, 4 … are bars
                let width = element == "w" ? 3 : 1
                result += Array(repeating: isBlack, count: width)
            }
        }
        return result
    }
}

/// Draws any list of stripes, like EAN13View does.
struct StripesView: View {
    let bars: [Bool]

    var body: some View {
        Canvas { context, size in
            guard !bars.isEmpty else { return }

            // Whole-point stripes keep the edges sharp; very long codes may go thinner
            let raw: CGFloat = size.width / CGFloat(bars.count)
            let module: CGFloat = raw >= 1 ? raw.rounded(.down) : raw
            let totalWidth = module * CGFloat(bars.count)
            let startX = (size.width - totalWidth) / 2

            for (index, isBlack) in bars.enumerated() where isBlack {
                let rect = CGRect(
                    x: startX + CGFloat(index) * module,
                    y: 0,
                    width: module,
                    height: size.height
                )
                context.fill(Path(rect), with: .color(.black))
            }
        }
    }
}

#Preview("EAN-8") {
    StripesView(bars: Barcodes.ean8("96385074"))
        .frame(height: 120)
        .padding()
}

#Preview("Code 39") {
    StripesView(bars: Barcodes.code39("PASSES-2026"))
        .frame(height: 120)
        .padding()
}

#Preview("Codabar") {
    StripesView(bars: Barcodes.codabar("A40156B"))
        .frame(height: 120)
        .padding()
}
