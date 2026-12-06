//
//  SettingsView.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @AppStorage("fullBrightness") private var fullBrightness = true
    @AppStorage("showMostUsed") private var showMostUsed = true
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("cardOrder") private var cardOrder = "name"
    @AppStorage("faceIDLock") private var faceIDLock = false
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query private var cards: [Pass]
    @State private var confirmDeleteAll = false
    @State private var confirmDeleteAllAgain = false
    @State private var sharedFile: SharedFile?
    @State private var exportFailed = false
    @State private var choosingFile = false
    @State private var fileToImport: ImportedFile?
    @State private var importFailed = false
    @State private var faceIDUnavailable = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    @Environment(\.openURL) private var openURL
    
    private var appLanguageName: String {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? "English"
        return name.capitalized
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    sectionTitle("Home")
                    Toggle(isOn: $showMostUsed) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "star", color: Color(hex: "#fba904"))
                            rowText("Show Most Used", "The pass you open most in the last 7 days.")
                        }
                    }
                    .settingsTile(Color(hex: "#fba904"))
                    
                    HStack(spacing: 12) {
                        SettingsIcon(symbol: "arrow.up.arrow.down", color: .appGrey)
                        Text("Order on the Passes tab")
                            .font(.appBodyMedium)
                        Spacer()
                        Picker("Order", selection: $cardOrder) {
                            Text("A–Z").tag("name")
                            Text("Most used").tag("used")
                            Text("Newest first").tag("newest")
                        }
                        .pickerStyle(.menu)
                        .tint(.secondary)
                    }
                    .settingsTile(.appGrey)
                    
                    sectionTitle("Scanning")
                    Toggle(isOn: $fullBrightness) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "sun.max", color: Color(hex: "#ff7900"))
                            rowText("Full brightness while scanning", "Scanners read codes faster on a bright screen.")
                        }
                    }
                    .settingsTile(Color(hex: "#ff7900"))
                    
                    sectionTitle("Appearance")
                    Picker("Appearance", selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                    .padding(8)
                    .background(colorScheme == .dark ? Color.white.opacity(0.08) : Color.appGrey.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                    
                    
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "globe", color: .appGrey)
                            Text("Language")
                            Spacer()
                            Text(appLanguageName)
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(.appGrey)
                    
                    sectionTitle("Privacy")
                    Toggle(isOn: faceIDBinding) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "lock", color: .appGrey)
                            rowText("Lock with Face ID", "Asks for Face ID every time you open the app.")
                        }
                    }
                    .settingsTile(.appGrey)
                    .alert("Face ID isn't set up", isPresented: $faceIDUnavailable) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text("Set up Face ID or a passcode in the iPhone's Settings first.")
                    }

                    sectionTitle("Data")
                    Button {
                        exportPasses()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "square.and.arrow.up", color: .appBlue)
                            rowText("Share passes", cards.isEmpty ? "No passes to share yet." : "Back up or send to someone.")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(.appBlue)
                    .disabled(cards.isEmpty)
                    .sheet(item: $sharedFile) { file in
                        ShareSheet(file: file)
                            .presentationDetents([.medium, .large])
                            .ignoresSafeArea()
                    }
                    .alert("Couldn't create the file", isPresented: $exportFailed) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text("Please try again.")
                    }

                    Button {
                        choosingFile = true
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "square.and.arrow.down", color: .appBlue)
                            rowText("Import passes", "Add passes from a backup or shared file.")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(.appBlue)
                    .fileImporter(isPresented: $choosingFile, allowedContentTypes: [.passesFile]) { result in
                        openFile(result)
                    }
                    .sheet(item: $fileToImport) { item in
                        ImportPassesView(file: item.file)
                    }
                    .alert("Couldn't read this file", isPresented: $importFailed) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text("It isn't a Passes file, or it's damaged.")
                    }
                    
                    Button {
                        confirmDeleteAll = true
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "trash", color: .appRed)
                            Text(cards.isEmpty ? "No passes to delete" : "Delete all passes")
                                .font(.appBodyMedium)
                                .foregroundStyle(Color.appRed)
                            Spacer()
                        }
                    }
                    .settingsTile(.appRed)
                    .disabled(cards.isEmpty)
                    .confirmationDialog("Delete \(cards.count) passes?", isPresented: $confirmDeleteAll, titleVisibility: .visible) {
                        Button("Delete all", role: .destructive) {
                            confirmDeleteAllAgain = true
                        }
                    } message: {
                        Text("Every pass and its photos will be removed from this phone. This can't be undone.")
                    }
                    .alert("Delete \(cards.count) passes for good?", isPresented: $confirmDeleteAllAgain) {
                        Button("Keep my passes", role: .cancel) { }
                        Button("Delete for good", role: .destructive) {
                            deleteAllCards()
                        }
                    } message: {
                        Text("There's no backup and no undo. Your passes and their photos will be gone from this phone.")
                    }

                    sectionTitle("About")
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Made by SUR")
                                .font(.appCaptionBold)
                                .foregroundStyle(colorScheme == .dark ? Lab.badgeText : Color.appBlue)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(colorScheme == .dark ? Lab.badge : Color.appBlue.opacity(0.16), in: Capsule())

                            Spacer()

                            Text("Version \(appVersion)")
                                .font(.appFootnote)
                                .foregroundStyle(colorScheme == .dark ? Lab.muted : .secondary)
                        }

                        Text("Passes")
                            .font(.appDisplay)
                            .tracking(-1)
                            .foregroundStyle(colorScheme == .dark ? Lab.text : .primary)

                        Text("No account. No tracking. Your passes stay on your phone.")
                            .font(.appSubheadline)
                            .foregroundStyle(colorScheme == .dark ? Lab.muted : .primary)
                        
                        Text("Want an app like this for your business?")
                            .font(.appFootnote)
                            .foregroundStyle(colorScheme == .dark ? Lab.muted : .secondary)

                        HStack(spacing: 8) {
                            Link(destination: URL(string: "https://madebysur.com/contact")!) {
                                HStack(spacing: 6) {
                                    Text("Let's talk")
                                    Image(systemName: "arrow.up.right")
                                }
                                .font(.appSubheadlineBold)
                                .foregroundStyle(colorScheme == .dark ? Lab.navy : .white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(colorScheme == .dark ? Lab.accent : Color.appBlue, in: Capsule())
                            }

                            Link(destination: URL(string: "https://lab.madebysur.com")!) {
                                HStack(spacing: 6) {
                                    Text("SUR Lab")
                                    Image(systemName: "arrow.up.right")
                                }
                                .font(.appSubheadlineBold)
                                .foregroundStyle(colorScheme == .dark ? Lab.text : .primary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(colorScheme == .dark ? Lab.badge : Color(.systemBackground), in: Capsule())
                            }
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(colorScheme == .dark ? Lab.card : Color.appBlue.opacity(0.10), in: RoundedRectangle(cornerRadius: 18))

                    Link(destination: URL(string: "https://github.com/martin-ritz/passes-swift")!) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "chevron.left.forwardslash.chevron.right", color: Color(hex: "#8806f9"))
                            rowText("Source code", "Read every line on GitHub. No hidden code, no trackers.")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(Color(hex: "#8806f9"))
                    
                    Link(destination: URL(string: "mailto:support@madebysur.com")!) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "envelope", color: Color(hex: "#1997e6"))
                            rowText("Support", "support@madebysur.com")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(Color(hex: "#1997e6"))
                    
                    Link(destination: URL(string: "https://madebysur.com/privacy")!) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "checkmark.shield", color: Color(hex: "#0B6E4F"))
                            rowText("Privacy policy", "Short. Nothing is collected.")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(Color(hex: "#0B6E4F"))

                    Link(destination: URL(string: "https://apps.apple.com/app/id6843033337?action=write-review")!) {
                        HStack(spacing: 12) {
                            SettingsIcon(symbol: "heart", color: .appRed)
                            rowText("Rate Passes", "A review helps others find the app.")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .settingsTile(.appRed)

                    Text("Passes \(appVersion) · Made by SUR")
                        .font(.appFootnote)
                        .foregroundStyle(.tertiary)
                        .padding(.top, 14)
                        .padding(.leading, 4)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .tint(.appBlue)
            }
            .navigationTitle("Settings")
            .toolbarTitleDisplayMode(.large)
        }
    }

    // MARK: - Helpers (inside the struct, after body)

    private func sectionTitle(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.appSubheadlineBold)
            .foregroundStyle(.secondary)
            .padding(.top, 20)
            .padding(.leading, 4)
    }

    private func rowText(_ title: LocalizedStringKey, _ subtitle: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.appBodyMedium)
            Text(subtitle)
                .font(.appFootnote)
                .foregroundStyle(.secondary)
                .tint(.secondary)
        }
        .multilineTextAlignment(.leading)
    }
    
    /// Turning the lock on asks for Face ID once, so nobody locks themselves out
    private var faceIDBinding: Binding<Bool> {
        Binding(
            get: { faceIDLock },
            set: { turnOn in
                guard turnOn else {
                    faceIDLock = false
                    return
                }
                Task {
                    switch await AppLock.checkOwner(reason: String(localized: "Turn on the lock for Passes")) {
                    case .success: faceIDLock = true
                    case .unavailable: faceIDUnavailable = true
                    case .failed: break
                    }
                }
            }
        )
    }

    private func exportPasses() {
        let name = String(localized: "Passes – \(Date.now.formatted(.dateTime.day().month(.abbreviated).year()))")
        if let url = try? PassesFile.write(cards, fileName: name) {
            sharedFile = SharedFile(
                url: url,
                title: String(localized: "\(cards.count) passes"),
                message: cards.count == 1
                    ? String(localized: "Here's my pass. Tap the file to add it in Passes.")
                    : String(localized: "Here are my passes. Tap the file to add them in Passes.")
            )
        } else {
            exportFailed = true
        }
    }

    private func openFile(_ result: Result<URL, Error>) {
        guard case .success(let url) = result,
              let file = try? PassesFile.read(from: url) else {
            importFailed = true
            return
        }
        fileToImport = ImportedFile(file: file)
    }

    private func deleteAllCards() {
        for card in cards {
            modelContext.delete(card)
        }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Pass.self, PassPhoto.self], inMemory: true)
}
