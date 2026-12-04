//
//  Pass.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import Foundation
import SwiftData

@Model
final class Pass {
    var storeName: String = ""
    var cardNumber: String = ""
    var colorHex: String = "#1A1A1A"
    var notes: String = ""
    var createdAt: Date = Date()
    var isPinned = false
    var pinOrder: Int = 0
    var openDates: [Date] = []
    var iconName: String = ""
    var codeType: String = "code128"
    @Relationship(deleteRule: .cascade, inverse: \PassPhoto.card)
    var photos: [PassPhoto]? = []

    init(storeName: String, cardNumber: String, colorHex: String, notes: String = "") {
        self.storeName = storeName
        self.cardNumber = cardNumber
        self.colorHex = colorHex
        self.notes = notes
    }
}

extension Pass {
    static var samples = [
        Pass(storeName: "Caramelo", cardNumber: "14062023", colorHex: "#1A1A1A", notes: "These are placeholder notes so that the section is not empty"),
        Pass(storeName: "Green Pharmacy", cardNumber: "8590000012345", colorHex: "#0B6E4F"),
        Pass(storeName: "Corner Coffee", cardNumber: "4006381333931", colorHex: "#0E7490"),
        Pass(storeName: "Iron Gym", cardNumber: "123421", colorHex: "#1A1A1A")
    ]
    
    func opens(since date: Date) -> Int {
        openDates.filter { $0 > date }.count
    }
    
    var sortedPhotos: [PassPhoto] {
        (photos ?? []).sorted { $0.createdAt > $1.createdAt }
    }
}
