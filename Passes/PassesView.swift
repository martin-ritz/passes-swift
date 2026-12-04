//
//  PassesView.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData

struct PassesView: View {
    @Query(sort: \Pass.storeName) private var cards: [Pass]
    @State private var showingAddCard = false
    @Namespace private var zoom
    @Environment(\.modelContext) private var modelContext
    @State private var cardToDelete: Pass?
    @State private var showingDeleteConfirm = false
    @State private var scanCard: Pass?
    @State private var detailsCard: Pass?
    @State private var cardToEdit: Pass?
    @AppStorage("cardOrder") private var cardOrder = "name"
    
    private func togglePin(_ card: Pass) {
        if card.isPinned {
            card.isPinned = false
        } else {
            let highest = cards.filter { $0.isPinned }.map { $0.pinOrder }.max() ?? -1
            card.pinOrder = highest + 1
            card.isPinned = true
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(sortedCards) { card in
                    PassView(card: card,
                             onPin: { togglePin(card) },
                             onInfo: { detailsCard = card })
                        .matchedTransitionSource(id: card.id, in: zoom)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            scanCard = card
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash") {
                                cardToDelete = card
                                showingDeleteConfirm = true
                            }
                            .tint(.red)
                            .environment(\.symbolVariants, .none)
                            Button("Edit", systemImage: "highlighter") {
                                cardToEdit = card
                            }
                            .tint(.appBlue)
                        }
                        .confirmationDialog("Delete \(card.storeName)?",
                                            isPresented: Binding(
                                                get: { showingDeleteConfirm && cardToDelete?.id == card.id },
                                                set: { showingDeleteConfirm = $0 }
                                            ),
                                            titleVisibility: .visible) {
                            Button("Delete", role: .destructive) {
                                modelContext.delete(card)
                            }
                        } message: {
                            Text("This can't be undone.")
                        }
                }
            }
            .listStyle(.plain)
            .contentMargins(.top, 12, for: .scrollContent)
            .navigationDestination(item: $scanCard) { card in
                PassDetailView(card: card)
                    .navigationTransition(.zoom(sourceID: card.id, in: zoom))
            }
            .navigationDestination(item: $detailsCard) { card in
                PassInfoView(card: card)
            }
            .navigationTitle("Passes")
            .toolbarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add Pass", systemImage: "plus") {
                        showingAddCard = true
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.appBlue)
                }
            }
            .sheet(isPresented: $showingAddCard) {
                AddPassFlow()
            }
            .sheet(item: $cardToEdit) { card in
                AddPassView(card: card)
            }
        }
    }
    private var sortedCards: [Pass] {
        switch cardOrder {
        case "used":
            cards.sorted { $0.openDates.count > $1.openDates.count }
        case "newest":
            cards.sorted { $0.createdAt > $1.createdAt }
        default:
            cards.sorted { $0.storeName.localizedStandardCompare($1.storeName) == .orderedAscending }
        }
    }
}


#Preview {
    PassesView()
        .modelContainer(for: Pass.self, inMemory: true)
}
