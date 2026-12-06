//
//  AddPassView.swift
//  Passes
//
//  Created by Martin Ritz on 27.11.2026.
//

import SwiftUI
import SwiftData
import PhotosUI

/// Places views next to each other and wraps to a new line when one doesn't fit,
/// like flex-wrap: wrap in CSS.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {   // doesn't fit: new line
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {   // doesn't fit: new line
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

struct AddPassView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var notes = ""
    
    @State private var storeName = ""
    @State private var cardNumber = ""
    
    @State private var numberUnlocked = false
    private var isNumberLocked: Bool {
        card != nil && !numberUnlocked
    }
    
    private var numberFits: Bool {
        cardNumber.isEmpty || codeType.isEmpty || BarcodeView.fits(cardNumber, type: codeType)
    }

    private var canSave: Bool {
        !storeName.isEmpty && !cardNumber.isEmpty && !codeType.isEmpty && numberFits
    }
    
    var card: Pass? = nil
    var startNumber: String = ""
    var startType: String = "code128"
    
    @State private var colorHex = "#E0A04A"
    
    @State private var iconName = ""
    @State private var showingIconPicker = false
    
    @State private var photos: [PhotoItem] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    
    @State private var codeType = "code128"
    
    private func savePhotos(to card: Pass) {
        let keptPhotos = photos.compactMap { $0.savedPhoto }

        for photo in card.sortedPhotos where !keptPhotos.contains(where: { $0.id == photo.id }) {
            modelContext.delete(photo)
        }

        for item in photos where item.savedPhoto == nil {
            let newPhoto = PassPhoto(imageData: item.data)
            modelContext.insert(newPhoto)
            newPhoto.card = card
        }
    }
    
    @State private var showCodeTypes = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Name")
                                .font(.appLabel)
                            TextField("Caramelo", text: $storeName)
                                .padding(.horizontal, 16)
                                .frame(height: 52)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(hex: "#8A8A91"), lineWidth: 1)
                                )
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Pass number")
                                .font(.appLabel)
                            HStack {
                                TextField("14062023", text: $cardNumber)
                                    .keyboardType(.asciiCapable)
                                    .textInputAutocapitalization(.characters)
                                    .autocorrectionDisabled()
                                    .disabled(isNumberLocked)
                                    .foregroundStyle(isNumberLocked ? .secondary : .primary)
                                if card != nil {
                                    Button(numberUnlocked ? "Lock number" : "Unlock number",
                                           systemImage: numberUnlocked ? "lock.open.fill" : "lock.fill") {
                                        numberUnlocked.toggle()
                                    }
                                    .labelStyle(.iconOnly)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 44, height: 44)
                                }
                            }
                            .padding(.leading, 16)
                            .padding(.trailing, 4)
                            .frame(height: 52)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(hex: "#8A8A91"), lineWidth: 1)
                            )

                            if isNumberLocked {
                                Text("Locked to prevent accidental changes. Tap the lock to edit.")
                                    .font(.appCaption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Code type")
                                .font(.appLabel)

                            Button {
                                showCodeTypes = true
                            } label: {
                                HStack {
                                    Text(CodeOption.label(for: codeType) ?? String(localized: "Choose"))
                                        .foregroundStyle(CodeOption.label(for: codeType) == nil ? .secondary : .primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 52)
                                .contentShape(Rectangle())
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(hex: "#8A8A91"), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .sheet(isPresented: $showCodeTypes) {
                                CodeTypeList(selection: $codeType)
                                    .presentationDetents([.medium, .large])
                            }
                            
                            if codeType.isEmpty {
                                    Text("Choose a code type")
                                        .font(.appCaption)
                                        .foregroundStyle(.red)
                                }
                            
                            if !numberFits {
                                Text(BarcodeView.requirement(codeType))
                                    .font(.appCaption)
                                    .foregroundStyle(.red)
                            }
                            
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Color")
                                .font(.appLabel)
                            HStack {
                                Text(colorHex)
                                    .fontDesign(.monospaced)
                                Spacer()
                                ColorPicker("Color",
                                            selection: Binding(
                                                get: { Color(hex: colorHex) },
                                                set: { colorHex = $0.toHex() }
                                            ),
                                            supportsOpacity: false)
                                    .labelsHidden()
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 52)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(hex: "#8A8A91"), lineWidth: 1)
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Icon")
                                .font(.appLabel)

                            Button {
                                showingIconPicker = true
                            } label: {
                                HStack(spacing: 12) {
                                    if iconName.isEmpty {
                                        Circle()
                                            .fill(Color(hex: colorHex))
                                            .frame(width: 10, height: 10)
                                            .frame(width: 30, height: 30)
                                    } else {
                                        Image(systemName: iconName)
                                            .foregroundStyle(Color(hex: colorHex))
                                            .frame(width: 30, height: 30)
                                            .background(Color(hex: colorHex).opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                                    }
                                    Text(iconName.isEmpty ? "No icon" : "Change icon")
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 52)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: "#8A8A91"), lineWidth: 1))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Photos")
                                .font(.appLabel)

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                                ForEach(photos) { item in
                                    PhotoThumbnail(imageData: item.data)
                                        .overlay(alignment: .topTrailing) {
                                            Button("Remove photo", systemImage: "minus.circle.fill") {
                                                photos.removeAll { $0.id == item.id }
                                            }
                                            .labelStyle(.iconOnly)
                                            .font(.title3)
                                            .foregroundStyle(.white, .red)
                                            .frame(width: 44, height: 44)
                                        }
                                }

                                PhotosPicker(selection: $pickerItems, matching: .images) {
                                    Color.secondary.opacity(0.08)
                                        .aspectRatio(1, contentMode: .fit)
                                        .overlay {
                                            Image(systemName: "plus")
                                                .font(.title2)
                                                .tint(.secondary)
                                        }
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                        .onChange(of: pickerItems) { _, newItems in
                            Task {
                                for item in newItems {
                                    if let data = try? await item.loadTransferable(type: Data.self) {
                                        photos.append(PhotoItem(data: data.shrunkForPhoto()))
                                    }
                                }
                                pickerItems = []
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.appLabel)
                            TextField("Be mindful about storing sensitive data.", text: $notes, axis: .vertical)
                                .lineLimit(3...6)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .frame(minHeight: 52, alignment: .topLeading)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(hex: "#8A8A91"), lineWidth: 1)
                                )
                        }
                    }
                    .padding(24)
                }
                Button {
                    if let card {
                        card.storeName = storeName
                        card.cardNumber = cardNumber
                        card.colorHex = colorHex
                        card.notes = notes
                        card.iconName = iconName
                        card.codeType = codeType
                        savePhotos(to: card)
                    } else {
                        let newCard = Pass(storeName: storeName, cardNumber: cardNumber,
                                                  colorHex: colorHex, notes: notes)
                        newCard.iconName = iconName
                        newCard.codeType = codeType
                        modelContext.insert(newCard)
                        savePhotos(to: newCard)
                    }
                    dismiss()
                } label: {
                    Text(card == nil ? "Save pass" : "Save changes")
                        .font(.appHeadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
                }
                .disabled(!canSave)
                .opacity(canSave ? 1 : 0.4)
                .padding(24)
            }
            .navigationTitle(card == nil ? "New pass" : "Edit pass")
            .sheet(isPresented: $showingIconPicker) {
                IconPickerView(iconName: $iconName, color: Color(hex: colorHex))
                
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) {
                        dismiss()
                    }
                    .tint(.secondary)
                }
            }
            .onAppear {
                if let card {
                    storeName = card.storeName
                    cardNumber = card.cardNumber
                    colorHex = card.colorHex
                    notes = card.notes
                    iconName = card.iconName
                    codeType = card.codeType
                    photos = card.sortedPhotos.map { PhotoItem(data: $0.imageData, savedPhoto: $0) }
                } else {
                    cardNumber = startNumber
                    codeType = startType
                }
            }
        }
        .font(.appBody)
        .interactiveDismissDisabled()
    }
}

#Preview {
    AddPassView()
        .modelContainer(for: Pass.self, inMemory: true)
}
