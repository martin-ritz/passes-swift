//
//  HomeView.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var showingAddCard = false
    @Namespace private var zoom
    @Query(sort: \Pass.createdAt) private var cards: [Pass]
    @AppStorage("showMostUsed") private var showMostUsed = true
    private func topCard(since date: Date) -> Pass? {
        let best = cards.max { $0.opens(since: date) < $1.opens(since: date)}
        if let best, best.opens(since: date) > 0 {
            return best
        }
        return nil
    }
    
    private var mostUsed: Pass? {
        let day: TimeInterval = 24 * 60 * 60
        return topCard(since: Date().addingTimeInterval(-7 * day))
            ?? topCard(since: Date().addingTimeInterval(-14 * day))
    }
    
    @State private var scanCard: Pass?
    @State private var detailsCard: Pass?
    
    private var pinnedCards: [Pass] {
        cards
            .filter { $0.isPinned == true }
            .sorted { $0.pinOrder < $1.pinOrder }
    }
    
    private func movePinned(from source: IndexSet, to destination: Int) {
        var reordered = pinnedCards
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, card) in reordered.enumerated() {
            card.pinOrder = index
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if cards.isEmpty {
                    ScrollView {
                        EmptyHomeView(onAdd: { showingAddCard = true })
                    }
                } else {
                    List {
                        Group {
                            if showMostUsed {
                                if let card = mostUsed {
                                    NavigationLink {
                                        PassDetailView(card: card)
                                            .navigationTransition(.zoom(sourceID: "mostUsed", in: zoom))
                                    } label: {
                                        MostUsedTile(card: card, onInfo: { detailsCard = card })
                                            .matchedTransitionSource(id: "mostUsed", in: zoom)
                                    }
                                    .navigationLinkIndicatorVisibility(.hidden)
                                    .buttonStyle(.plain)
                                } else {
                                    MostUsedPlaceholder()
                                }
                            }

                            HStack {
                                Image(systemName: "pin.fill")
                                Text(pinnedCards.isEmpty ? "Pinned passes will appear here" : "Pinned")
                            }
                            .foregroundStyle(.secondary)
                            .padding(.top, showMostUsed ? 36 : 0)
                            
                            ForEach(pinnedCards) { card in
                                PassView(card: card,
                                         onInfo: { detailsCard = card })
                                    .contentShape(.dragPreview, RoundedRectangle(cornerRadius: 16))
                                    .matchedTransitionSource(id: card.id, in: zoom)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        scanCard = card
                                    }
                            }
                            .onMove(perform: movePinned)
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }
                    .listStyle(.plain)
                    .listRowSpacing(8)
                    .contentMargins(.top, 12, for: .scrollContent)
                    .contentMargins(.horizontal, 16, for: .scrollContent)
                }
            }
            .navigationTitle("Home")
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
            .navigationDestination(item: $scanCard) { card in
                PassDetailView(card: card)
                    .navigationTransition(.zoom(sourceID: card.id, in: zoom))
            }
            .navigationDestination(item: $detailsCard) { card in
                PassInfoView(card: card)
            }
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: Pass.self, inMemory: true)
}
