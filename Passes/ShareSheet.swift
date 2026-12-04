//
//  ShareSheet.swift
//  Passes
//
//  The normal iOS share sheet (AirDrop, Messages, Save to Files…) for one .passes file.
//  Shows the app icon and a title at the top, and adds a short message
//  when the file is sent through Messages, Mail or a chat app.
//

import SwiftUI
import LinkPresentation

struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
    var title = "Passes"
    var message: String? = nil
}

struct ShareSheet: UIViewControllerRepresentable {
    let file: SharedFile

    func makeUIViewController(context: Context) -> UIActivityViewController {
        var items: [Any] = [PassesFileItem(url: file.url, title: file.title)]
        if let message = file.message {
            items.append(MessageItem(text: message))
        }
        return UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// The file itself, plus the title and icon shown at the top of the share sheet
nonisolated final class PassesFileItem: NSObject, UIActivityItemSource {
    let url: URL
    let title: String

    init(url: URL, title: String) {
        self.url = url
        self.title = title
    }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any {
        url
    }

    func activityViewController(_ controller: UIActivityViewController,
                                itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        url
    }

    func activityViewController(_ controller: UIActivityViewController,
                                subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        title
    }

    func activityViewControllerLinkMetadata(_ controller: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = title
        metadata.originalURL = url
        if let icon = UIImage(named: "AppIconSVG") {
            metadata.iconProvider = NSItemProvider(object: icon)
        }
        return metadata
    }
}

/// A short text that goes along with the file, only where a message makes sense
nonisolated final class MessageItem: NSObject, UIActivityItemSource {
    let text: String

    init(text: String) {
        self.text = text
    }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any {
        text
    }

    func activityViewController(_ controller: UIActivityViewController,
                                itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        guard let activityType else { return nil }
        if activityType == .message || activityType == .mail {
            return text
        }
        // Chat apps like WhatsApp, Telegram, Messenger, Signal
        let chatApps = ["whatsapp", "telegram", "messenger", "signal"]
        let name = activityType.rawValue.lowercased()
        return chatApps.contains { name.contains($0) } ? text : nil
    }
}
