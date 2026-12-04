//
//  BarcodeView.swift
//  Passes
//
//  Created by Martin Ritz on 26.11.2026.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct BarcodeView: View {
    let value: String
    var type: String = "code128"

    var body: some View {
        if type == "ean13" && EAN13View.isValid(value) {
            EAN13View(value: value)
        } else if let image = makeCode(from: value) {
            if BarcodeView.isSquare(type) {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
            } else {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
            }
        } else {
            Text("Can't make a code for this number")
                .foregroundStyle(.secondary)
        }
    }

    static func isSquare(_ type: String) -> Bool {
        type == "qr" || type == "aztec"
    }

    /// Readable name for a code type, e.g. "ean13" → "EAN-13"
    static func displayName(_ type: String) -> String {
        switch type {
        case "qr": "QR code"
        case "aztec": "Aztec"
        case "pdf417": "PDF417"
        case "ean13": "EAN-13"
        case "ean8": "EAN-8"
        case "upce": "UPC-E"
        case "code39": "Code 39"
        case "code93": "Code 93"
        case "datamatrix": "Data Matrix"
        case "itf14": "ITF-14"
        default: "Code 128"
        }
    }

    func makeCode(from text: String) -> UIImage? {
        let message = Data(text.utf8)
        let output: CIImage?

        switch type {
        case "qr":
            let filter = CIFilter.qrCodeGenerator()
            filter.message = message
            filter.correctionLevel = "M"
            output = filter.outputImage
        case "aztec":
            let filter = CIFilter.aztecCodeGenerator()
            filter.message = message
            output = filter.outputImage
        case "pdf417":
            let filter = CIFilter.pdf417BarcodeGenerator()
            filter.message = message
            output = filter.outputImage
        default:
            let filter = CIFilter.code128BarcodeGenerator()
            filter.message = message
            output = filter.outputImage
        }

        guard let output else { return nil }
        let context = CIContext()
        guard let cgImage = context.createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

#Preview("Code 128") {
    BarcodeView(value: "2000000005678")
        .frame(height: 120)
        .padding()
}

#Preview("EAN-13") {
    BarcodeView(value: "4006381333931", type: "ean13")
        .frame(height: 120)
        .padding()
}

#Preview("QR") {
    BarcodeView(value: "TK-8F2A91C4", type: "qr")
        .frame(height: 200)
        .padding()
}
