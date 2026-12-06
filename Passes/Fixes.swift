//
//  Fixes.swift
//  Passes
//
//  Created by Martin Ritz on 06.12.2026.
//

import Foundation
import SwiftData

//v1.2 fix below, delete for 1.3
enum OneTimeFixes {
    /// Version 1.0 sometimes saved EAN-13 passes with a wrong code type (e.g. "upce").
    /// Turns those back into "ean13". Touches nothing else.
    @MainActor
    static func repairCodeTypes(in context: ModelContext) {
        let known = Set(CodeOption.all.map(\.id))
        guard let passes = try? context.fetch(FetchDescriptor<Pass>()) else { return }

        for pass in passes where !known.contains(pass.codeType) {
            if isValidEAN13(pass.cardNumber) {
                pass.codeType = "ean13"
            }
        }
        try? context.save()
    }

    /// 13 digits, and the last one matches the EAN check digit.
    private static func isValidEAN13(_ number: String) -> Bool {
        let digits = number.compactMap(\.wholeNumberValue)
        guard number.count == 13, digits.count == 13 else { return false }

        let sum = digits.prefix(12).enumerated().reduce(0) { total, item in
            total + item.element * (item.offset.isMultiple(of: 2) ? 1 : 3)
        }
        return (10 - sum % 10) % 10 == digits[12]
    }
}
//v1.2 fix above, delete for 1.3
