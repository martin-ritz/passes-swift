//
//  EAN13View.swift
//  Passes
//
//  Draws an EAN-13 barcode (the usual supermarket code) as 95 thin stripes.
//

import SwiftUI

struct EAN13View: View {
    let value: String

    var body: some View {
        Canvas { context, size in
            let bars = EAN13View.pattern(for: value)
            guard !bars.isEmpty else { return }

            // Whole-point stripe width keeps the edges sharp for scanners
            let module = max(1, floor(size.width / CGFloat(bars.count)))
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

    // True only for exactly 13 plain digits
    static func isValid(_ value: String) -> Bool {
        value.count == 13 && value.allSatisfy { $0.isASCII && $0.isNumber }
    }

    // Turns "4006381333931" into 95 true/false stripes
    static func pattern(for value: String) -> [Bool] {
        guard isValid(value) else { return [] }
        let digits = value.compactMap { Int(String($0)) }

        let l = ["0001101", "0011001", "0010011", "0111101", "0100011",
                 "0110001", "0101111", "0111011", "0110111", "0001011"]
        let g = ["0100111", "0110011", "0011011", "0100001", "0011101",
                 "0111001", "0000101", "0010001", "0001001", "0010111"]
        let r = ["1110010", "1100110", "1101100", "1000010", "1011100",
                 "1001110", "1010000", "1000100", "1001000", "1110100"]
        let parity = ["LLLLLL", "LLGLGG", "LLGGLG", "LLGGGL", "LGLLGG",
                      "LGGLLG", "LGGGLL", "LGLGLG", "LGLGGL", "LGGLGL"]

        var code = "101"                                   // start
        let leftMix = Array(parity[digits[0]])             // first digit picks the L/G mix
        for i in 1...6 {
            code += leftMix[i - 1] == "L" ? l[digits[i]] : g[digits[i]]
        }
        code += "01010"                                    // middle
        for i in 7...12 {
            code += r[digits[i]]
        }
        code += "101"                                      // end

        return code.map { $0 == "1" }
    }
}

#Preview {
    EAN13View(value: "4006381333931")
        .frame(height: 130)
        .padding()
}
