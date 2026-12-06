//
//  ImportPassesView.swift
//  Passes
//
//  Shows every pass in a .passes file with a checkmark.
//  Passes already on this phone are greyed out and can't be picked.
//

import SwiftUI
import SwiftData

struct ImportedFile: Identifiable {
    let id = UUID()
    let file: PassesFile
}

struct ImportPassesView: View {
    let file: PassesFile

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Query private var cards: [Pass]
    @State private var selected: Set<Int> = []

    /// Positions of the passes that aren't on this phone yet
    private var newIndices: [Int] {
        file.passes.indices.filter { !alreadySaved(file.passes[$0]) }
    }

    private var allSelected: Bool {
        selected.count == newIndices.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(summary)
                        .font(.appSubheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 8)

                    ForEach(file.passes.indices, id: \.self) { index in
                        row(index)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    importSelected()
                } label: {
                    Text(buttonTitle)
                        .font(.appHeadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
                }
                .disabled(selected.isEmpty)
                .opacity(selected.isEmpty ? 0.4 : 1)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }
            .navigationTitle("Import passes")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                if newIndices.count > 1 {
                    ToolbarItem(placement: .primaryAction) {
                        Button(allSelected ? "Deselect all" : "Select all") {
                            selected = allSelected ? [] : Set(newIndices)
                        }
                    }
                }
            }
            .onAppear {
                selected = Set(newIndices)
            }
        }
    }

    // MARK: - Helpers

    private func row(_ index: Int) -> some View {
        let entry = file.passes[index]
        let exists = alreadySaved(entry)
        let isOn = selected.contains(index)
        let color = Color(hex: entry.colorHex)

        return Button {
            if isOn {
                selected.remove(index)
            } else {
                selected.insert(index)
            }
        } label: {
            HStack(spacing: 12) {
                if entry.iconName.isEmpty {
                    Circle()
                        .fill(color)
                        .frame(width: 10, height: 10)
                        .frame(width: 30, height: 30)
                } else {
                    Image(systemName: entry.iconName)
                        .foregroundStyle(color)
                        .frame(width: 30, height: 30)
                        .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.storeName)
                        .font(.appBodyMedium)
                    Text(exists ? String(localized: "Already in your passes") : details(entry))
                        .font(.appFootnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: isOn || exists ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(exists ? Color.secondary.opacity(0.4) : (isOn ? Color.appBlue : Color.secondary))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(colorScheme == .dark ? 0.24 : 0.10),
                        in: RoundedRectangle(cornerRadius: 16))
            .opacity(exists ? 0.6 : 1)
        }
        .buttonStyle(.plain)
        .disabled(exists)
    }

    /// A pass counts as "already there" when a pass with the same number exists
    private func alreadySaved(_ entry: PassesFile.Entry) -> Bool {
        cards.contains { $0.cardNumber == entry.cardNumber }
    }

    private func details(_ entry: PassesFile.Entry) -> String {
        let photos = entry.photos.count
        if photos == 0 { return entry.cardNumber }
        return String(localized: "\(entry.cardNumber) · \(photos) photos")
    }

    private var summary: String {
        let total = file.passes.count
        let existing = total - newIndices.count
        if newIndices.isEmpty {
            return String(localized: "You already have every pass in this file.")
        }
        let inFile = String(localized: "\(total) passes in this file.")
        if existing == 0 { return inFile }
        return inFile + " " + String(localized: "\(existing) already on this phone.")
    }

    private var buttonTitle: String {
        selected.isEmpty
            ? String(localized: "Choose passes to add")
            : String(localized: "Add \(selected.count) passes")
    }
    
    /// "1 pass", "3 passes"
    private func count(_ n: Int, _ one: String, _ many: String) -> String {
        "\(n) " + (n == 1 ? one : many)
    }

    private func importSelected() {
        for index in selected.sorted() {
            let entry = file.passes[index]
            let pass = Pass(storeName: entry.storeName, cardNumber: entry.cardNumber,
                            colorHex: entry.colorHex, notes: entry.notes)
            pass.codeType = entry.codeType
            pass.iconName = entry.iconName
            pass.createdAt = entry.createdAt
            modelContext.insert(pass)

            for saved in entry.photos {
                let photo = PassPhoto(imageData: saved.imageData)
                photo.createdAt = saved.createdAt
                modelContext.insert(photo)
                photo.card = pass
            }
        }
        dismiss()
    }
}

#Preview {
    ImportPassesView(file: PassesFile(passes: [
        .init(storeName: "Lidl", cardNumber: "4006381333931", codeType: "ean13",
              colorHex: "#0050AA", iconName: "cart", notes: "", createdAt: .now, photos: []),
        .init(storeName: "Iron Gym", cardNumber: "123421", codeType: "code128",
              colorHex: "#1A1A1A", iconName: "", notes: "", createdAt: .now, photos: [])
    ]))
    .modelContainer(for: [Pass.self, PassPhoto.self], inMemory: true)
}
