//
//  PassesFile.swift
//  Passes
//
//  What goes inside a .passes file: used for backups and for sharing passes.
//

import Foundation
import UniformTypeIdentifiers

struct PassesFile: Codable {
    var version = 1
    var exportedAt = Date()
    var passes: [Entry]

    /// One pass, written as plain data (no SwiftData).
    struct Entry: Codable {
        var storeName: String
        var cardNumber: String
        var codeType: String
        var colorHex: String
        var iconName: String
        var notes: String
        var createdAt: Date
        var photos: [Photo]
    }

    struct Photo: Codable {
        var imageData: Data
        var createdAt: Date
    }
}

extension PassesFile {
    /// Packs passes into a .passes file and gives back where it was saved.
    static func write(_ passes: [Pass], fileName: String) throws -> URL {
        let entries = passes.map { pass in
            Entry(
                storeName: pass.storeName,
                cardNumber: pass.cardNumber,
                codeType: pass.codeType,
                colorHex: pass.colorHex,
                iconName: pass.iconName,
                notes: pass.notes,
                createdAt: pass.createdAt,
                photos: pass.sortedPhotos.map { Photo(imageData: $0.imageData, createdAt: $0.createdAt) }
            )
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(PassesFile(passes: entries))

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(fileName).passes")
        try data.write(to: url, options: .atomic)
        return url
    }
}

extension PassesFile {
    /// Opens a .passes file and unpacks the passes inside.
    static func read(from url: URL) throws -> PassesFile {
        let canAccess = url.startAccessingSecurityScopedResource()
        defer { if canAccess { url.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(PassesFile.self, from: data)
    }
}

extension UTType {
    /// The .passes file type (declared in Info.plist).
    static let passesFile = UTType(exportedAs: "com.caramelouniverse.passes.file")
}
