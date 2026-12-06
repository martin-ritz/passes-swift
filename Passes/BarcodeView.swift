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
        } else if let bars = BarcodeView.stripes(for: value, type: type) {
                StripesView(bars: bars)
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
    
    /// Stripes for the types drawn by hand (nil = not one of them, or the value doesn't fit)
    static func stripes(for value: String, type: String) -> [Bool]? {
        let bars: [Bool]
        switch type {
        case "ean8": bars = Barcodes.ean8(value)
        case "code39": bars = Barcodes.code39(value)
        case "codabar": bars = Barcodes.codabar(value)
        default: return nil
        }
        return bars.isEmpty ? nil : bars
    }
    
    /// Can this value be drawn as this code type?
    static func fits(_ value: String, type: String) -> Bool {
        switch type {
        case "ean13": EAN13View.isValid(value)
        case "ean8": Barcodes.isValidEAN8(value)
        case "code39": Barcodes.isValidCode39(value)
        case "codabar": Barcodes.isValidCodabar(value)
        case "code128": !value.isEmpty && value.allSatisfy(\.isASCII)
        default: !value.isEmpty                       // QR, Aztec, PDF417 take anything
        }
    }

    /// What a code type needs, shown under the form when the number doesn't fit
    static func requirement(_ type: String) -> String {
        switch type {
        case "ean13": String(localized: "EAN-13 needs exactly 13 digits.")
        case "ean8": String(localized: "EAN-8 needs exactly 8 digits.")
        case "code39": String(localized: "Code 39 allows A–Z, 0–9, spaces and - . $ / + %")
        case "codabar": String(localized: "Codabar allows digits and - $ : / . +")
        case "code128": String(localized: "Code 128 can't show letters with accents.")
        default: String(localized: "This number can't be shown as this code type.")
        }
    }

    /// Readable name for a code type, e.g. "ean13" → "EAN-13"
    static func displayName(_ type: String) -> String {
        switch type {
        case "qr": String(localized: "QR code")
        case "aztec": "Aztec"
        case "pdf417": "PDF417"
        case "ean13": "EAN-13"
        case "ean8": "EAN-8"
        case "upce": "UPC-E"
        case "code39": "Code 39"
        case "code93": "Code 93"
        case "datamatrix": "Data Matrix"
        case "itf14": "ITF-14"
        case "codabar": "Codabar"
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

#Preview("EAN-8") {
    BarcodeView(value: "96385074", type: "ean8")
        .frame(height: 120)
        .padding()
}

#Preview("Code 39") {
    BarcodeView(value: "PASSES-2026", type: "code39")
        .frame(height: 120)
        .padding()
}

#Preview("Codabar") {
    BarcodeView(value: "A40156B", type: "codabar")
        .frame(height: 120)
        .padding()
}
