//
//  CodeScanner.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI
import VisionKit
import Vision

struct CodeScanner: UIViewControllerRepresentable {
    var onFound: (String, String) -> Void      // number, type

    // 1. Create the scanner
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode()],   // every kind of code
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    // 2. Keep it scanning
    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        if !scanner.isScanning {
            try? scanner.startScanning()
        }
    }

    // 3. The listener
    func makeCoordinator() -> Coordinator {
        Coordinator(onFound: onFound)
    }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onFound: (String, String) -> Void
        private var done = false

        init(onFound: @escaping (String, String) -> Void) {
            self.onFound = onFound
        }

        // Called when the camera sees something new
        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard !done else { return }
            for item in addedItems {
                if case .barcode(let code) = item, let value = code.payloadStringValue {
                    done = true
                    dataScanner.stopScanning()
                    onFound(value, Self.shortName(for: code.observation.symbology))
                    return
                }
            }
        }

        // Apple's long type names → your short ones
        static func shortName(for symbology: VNBarcodeSymbology) -> String {
            switch symbology {
            case .qr: "qr"
            case .ean13: "ean13"
            case .ean8: "ean8"
            case .upce: "upce"
            case .code128: "code128"
            case .code39: "code39"
            case .code93: "code93"
            case .pdf417: "pdf417"
            case .aztec: "aztec"
            case .dataMatrix: "datamatrix"
            case .itf14: "itf14"
            default: "code128"
            }
        }
    }
}
