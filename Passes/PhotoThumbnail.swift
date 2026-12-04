//
//  PhotoThumbnail.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct PhotoThumbnail: View {
    let imageData: Data

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image = UIImage(data: imageData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
