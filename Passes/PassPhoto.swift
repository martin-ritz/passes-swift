//
//  PassPhoto.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import Foundation
import SwiftData

@Model
final class PassPhoto {
    @Attribute(.externalStorage) var imageData: Data = Data()
    var createdAt: Date = Date()
    var card: Pass?

    init(imageData: Data) {
        self.imageData = imageData
    }
}
