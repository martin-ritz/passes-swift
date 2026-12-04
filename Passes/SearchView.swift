//
//  SearchView.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData

struct SearchView: View {
    let query: String
    
    private var results: [Pass] {
        if query.isEmpty {
            return []
        }
        return cards.filter { card in
            card.storeName.localizedStandardContains(query)
            || card.notes.localizedStandardContains(query)
        }
    }
    
    @Query private var cards: [Pass]
    
    @State private var scanCard: Pass?
    @State private var detailsCard: Pass?
    
    var body: some View {
        Group {
            if query.isEmpty {
                Color.clear
            } else if results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List(results) { card in
                    PassView(card: card, onInfo: { detailsCard = card })
                        .contentShape(Rectangle())
                        .onTapGesture { scanCard = card }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                .listStyle(.plain)
                .listRowSpacing(8)
                .contentMargins(.horizontal, 16, for: .scrollContent)
            }
        }
        .navigationTitle("Search")
        .tint(.appBlue)
        .navigationDestination(item: $scanCard) { card in
            PassDetailView(card: card)
        }
        .navigationDestination(item: $detailsCard) { card in
            PassInfoView(card: card)
        }
    }
}

#Preview {
    SearchView(query: "Tesco")
}
