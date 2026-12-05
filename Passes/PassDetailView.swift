//
//  PassDetailView.swift
//  Passes
//
//  Created by Martin Ritz on 26.11.2026.
//

import SwiftUI

struct PassDetailView: View {
    let card: Pass
    @State private var copied = false
    @State private var previousBrightness: CGFloat = 0.5
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        VStack(spacing: 20) {
            Text(card.storeName)
                .font(.appLargeTitle)
            VStack(spacing: 0) {
                BarcodeView(value: card.cardNumber, type: card.codeType)
                    .frame(height: BarcodeView.isSquare(card.codeType) ? 240 : 130)
                ViewThatFits(in: .horizontal) {
                    Text(card.cardNumber)
                        .font(.title2)
                        .fontDesign(.monospaced)
                        .tracking(2)
                        .fixedSize(horizontal: true, vertical: false)
                    Color.clear.frame(height: 0)
                }
            }
            .environment(\.colorScheme, .light)
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.secondary, lineWidth: 2)
            )
            Spacer()
        }
        .padding()
        .padding(.top, 50)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .environment(\.colorScheme, .dark)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            previousBrightness = screen?.brightness ?? 0.5
            screen?.brightness = 1
            card.openDates.append(Date())
            card.openDates.removeAll { $0 < Date().addingTimeInterval(-14 * 24 * 60 * 60) }
        }
        .onDisappear {
            screen?.brightness = previousBrightness
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .active {
                previousBrightness = screen?.brightness ?? previousBrightness
                screen?.brightness = 1
            } else {
                screen?.brightness = previousBrightness
            }
        }
    }
    private var screen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .screen
    }
}

#Preview {
    NavigationStack {
            PassDetailView(card: Pass.samples[0])
        }
}

#Preview("Dark") {
    NavigationStack {
        PassDetailView(card: Pass.samples[0])
    }
    .preferredColorScheme(.dark)
}
