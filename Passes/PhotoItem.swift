//
//  PhotoItem.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct PhotoItem: Identifiable {
    let id = UUID()
    let data: Data
    var savedPhoto: PassPhoto? = nil
}

extension Data {
    func shrunkForPhoto(maxSide: CGFloat = 1600) -> Data {
        guard let image = UIImage(data: self) else { return self }
        let scale = Swift.min(1, maxSide / Swift.max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.8) ?? self
    }
}
