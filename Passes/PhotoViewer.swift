//
//  PhotoViewer.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct PhotoViewer: View {
    let photos: [PassPhoto]
    @State var currentID: PassPhoto.ID
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()

                TabView(selection: $currentID) {
                    ForEach(photos) { photo in
                        ZStack {
                            if let image = UIImage(data: photo.imageData) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                            }
                        }
                        .tag(photo.id)
                    }
                }
                .tabViewStyle(.page)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) {
                        dismiss()
                    }
                }
            }
        }
        .environment(\.colorScheme, .dark)
    }
}
