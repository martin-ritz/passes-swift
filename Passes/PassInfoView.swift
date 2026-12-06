//
//  PassInfoView.swift
//  Passes
//
//  Created by Martin Ritz on 28.11.2026.
//

import SwiftUI
import SwiftData
import PhotosUI

struct PassInfoView: View {
    let card: Pass

    @State private var copied = false
    @State private var cardToEdit: Pass?
    @State private var tappedDelete = false
    @State private var viewerPhoto: PassPhoto?
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var sharedFile: SharedFile?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private var emptySlots: Int {
        max(0, 3 - (card.sortedPhotos.count + 1))
    }

    private var opensThisWeek: Int {
        card.opens(since: Date().addingTimeInterval(-7 * 24 * 60 * 60))
    }
    
    @State private var scanCard: Pass?
    @State private var showFullCode = false

    private var isLongCode: Bool {
        card.cardNumber.count > 20
    }

    private var fullCodeToggle: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                showFullCode.toggle()
            }
        } label: {
            HStack(spacing: 6) {
                Text(showFullCode ? "Hide full code" : "Show full code")
                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(showFullCode ? 180 : 0))
            }
            .font(.appBodyMedium)
            .foregroundStyle(Color.appBlue)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    @Environment(\.colorScheme) private var colorScheme

    private var neutralFill: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.appGrey.opacity(0.10)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Button {
                    scanCard = card
                } label: {
                    VStack(spacing: 14) {
                        VStack(spacing: 8) {
                            BarcodeView(value: card.cardNumber, type: card.codeType)
                                .frame(height: BarcodeView.isSquare(card.codeType) ? 180 : 72)
                            ViewThatFits(in: .horizontal) {
                                Text(card.cardNumber)
                                    .font(.appBodyMedium)
                                    .monospacedDigit()
                                    .tracking(1.7)
                                    .foregroundStyle(.black)
                                    .fixedSize(horizontal: true, vertical: false)
                                Color.clear.frame(height: 0)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)
                        .padding(.horizontal, 18)
                        .padding(.bottom, 12)
                        .background(.white, in: RoundedRectangle(cornerRadius: 12))

                        Label("Tap to scan", systemImage: "sun.max")
                            .font(.appSubheadlineBold)
                            .foregroundStyle(Color(hex: card.colorHex))
                    }
                    .padding(18)
                    .background(Color(hex: card.colorHex).opacity(colorScheme == .dark ? 0.24 : 0.10),
                                in: RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(.plain)

                // MARK: Pass number
                VStack(alignment: .leading, spacing: 8) {
                    Text("Pass number")
                        .font(.appSubheadlineBold)
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: showFullCode ? .top : .center, spacing: 12) {
                            SettingsIcon(symbol: "number.sign", color: .appGrey)
                            if isLongCode && !showFullCode {
                                fullCodeToggle
                            } else {
                                Text(card.cardNumber)
                                    .fontDesign(.monospaced)
                                    .textSelection(.enabled)
                                    .tracking(isLongCode ? 0.5 : 2)
                                    .padding(.top, showFullCode ? 4 : 0)
                            }
                            Spacer(minLength: 0)
                            Button("Copy number", systemImage: copied ? "checkmark" : "document.on.document") {
                                UIPasteboard.general.string = card.cardNumber
                                copied = true
                                Task {
                                    try? await Task.sleep(for: .seconds(2))
                                    copied = false
                                }
                            }
                            .labelStyle(.iconOnly)
                            .frame(width: 33, height: 44)
                            .padding(.vertical, -12)
                            .tint(.appBlue)
                        }

                        if isLongCode && showFullCode {
                            fullCodeToggle
                                .padding(.leading, 42)
                        }
                    }
                    .settingsTile(.appGrey)
                }

                // MARK: Notes
                if !card.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.appSubheadlineBold)
                            .foregroundStyle(.secondary)
                        HStack(alignment: .top, spacing: 12) {
                            SettingsIcon(symbol: "pencil.and.list.clipboard", color: .appGrey)
                            Text(card.notes)
                                .padding(.top, 4)
                            Spacer()
                        }
                        .settingsTile(.appGrey)
                    }
                }

                // MARK: Photos
                VStack(alignment: .leading, spacing: 8) {
                    Text("Photos")
                        .font(.appSubheadlineBold)
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                        ForEach(card.sortedPhotos) { photo in
                            PhotoThumbnail(imageData: photo.imageData)
                                .onTapGesture {
                                    viewerPhoto = photo
                                }
                        }

                        PhotosPicker(selection: $pickerItems, matching: .images) {
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color.appGrey.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Image(systemName: "plus")
                                        .font(.title2)
                                        .foregroundStyle(Color.appGrey)
                                }
                        }

                        ForEach(0..<emptySlots, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.appGrey.opacity(0.08))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Image(systemName: "photo")
                                        .foregroundStyle(Color.appGrey.opacity(0.5))
                                }
                        }
                    }
                    .padding(8)
                    .background(neutralFill, in: RoundedRectangle(cornerRadius: 16))
                }
                .onChange(of: pickerItems) { _, newItems in
                    Task {
                        for item in newItems {
                            if let data = try? await item.loadTransferable(type: Data.self) {
                                let photo = PassPhoto(imageData: data.shrunkForPhoto())
                                modelContext.insert(photo)
                                photo.card = card
                            }
                        }
                        pickerItems = []
                    }
                }

                // MARK: Details
                VStack(alignment: .leading, spacing: 8) {
                    Text("Details")
                        .font(.appSubheadlineBold)
                        .foregroundStyle(.secondary)

                    detailRow(symbol: "calendar", title: String(localized: "Added"),
                              value: card.createdAt.formatted(date: .long, time: .omitted))
                    detailRow(symbol: "eye", title: String(localized: "Opened"),
                              value: String(localized: "\(opensThisWeek)× this week"))
                    detailRow(symbol: "pin.fill", title: String(localized: "Pinned"),
                              value: card.isPinned ? String(localized: "Yes") : String(localized: "No"))
                    detailRow(symbol: BarcodeView.isSquare(card.codeType) ? "qrcode" : "barcode",
                              title: String(localized: "Code type"),
                              value: BarcodeView.displayName(card.codeType))
                }

                // MARK: Delete
                Button {
                    tappedDelete = true
                } label: {
                    Label("Delete pass", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                        .font(.appBodyMedium)
                        .background(colorScheme == .dark ? Color.white.opacity(0.08) : Color.appRed.opacity(0.10),
                                    in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(.top, 12)
                .tint(.appRed)
                .confirmationDialog("Delete this pass?", isPresented: $tappedDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        modelContext.delete(card)
                        dismiss()
                    }
                } message: {
                    Text("This pass and its photos will be removed from this phone. This can't be undone.")
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(card.storeName)
        .toolbarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Share pass", systemImage: "square.and.arrow.up") {
                    sharePass()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit", systemImage: "highlighter") {
                    cardToEdit = card
                }
                .buttonStyle(.glassProminent)
                .tint(.appBlue)
            }
        }
        .sheet(item: $cardToEdit) { card in
            AddPassView(card: card)
        }
        .sheet(item: $sharedFile) { file in
            ShareSheet(file: file)
                .presentationDetents([.medium, .large])
                .ignoresSafeArea()
        }
        .fullScreenCover(item: $viewerPhoto) { photo in
            PhotoViewer(photos: card.sortedPhotos, currentID: photo.id)
        }
        .navigationDestination(item: $scanCard) { card in
            PassDetailView(card: card)
        }
    }

    /// Packs just this pass into a .passes file and opens the share sheet
    private func sharePass() {
        let name = card.storeName
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        if let url = try? PassesFile.write([card], fileName: name.isEmpty ? String(localized: "Pass") : name) {
            sharedFile = SharedFile(
                url: url,
                title: card.storeName,
                message: String(localized: "Here's my \(card.storeName) pass. Tap the file to add it in Passes.")
            )
        }
    }

    private func detailRow(symbol: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            SettingsIcon(symbol: symbol, color: .appGrey)
            Text(title)
                .font(.appBodyMedium)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
        .settingsTile(.appGrey)
    }
}

#Preview {
    NavigationStack {
        PassInfoView(card: Pass.samples[0])
    }
}
