//
//  ScanView.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI
import VisionKit
import AVFoundation

struct ScanView: View {
    var onFound: (String, String) -> Void     // number, type
    var onTypeInstead: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var cameraReady = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if cameraReady {
                CodeScanner(onFound: onFound)
                    .ignoresSafeArea()
            }

            VStack {
                HStack {
                    Spacer()
                    Button(role: .close) { dismiss() }
                }
                Text("Point the camera at the code on your pass")
                    .font(.appHeadline)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)

                Spacer()

                Button(action: onTypeInstead) {
                    Text("Type it in instead")
                        .font(.appHeadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(24)
        }
        .environment(\.colorScheme, .dark)
        .task {
            let allowed = await AVCaptureDevice.requestAccess(for: .video)
            if allowed && DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
                cameraReady = true
            } else {
                onTypeInstead()
            }
        }
    }
}
