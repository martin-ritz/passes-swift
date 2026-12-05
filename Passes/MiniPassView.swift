//
//  MiniPassView.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI

struct MiniPassView: View {    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "pawprint")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: "#E0A04A"))
                    .frame(width: 30, height: 30)
                    .background(Color(hex: "#E0A04A").opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                Text("Caramelo")
                    .font(.appHeadline)
                Spacer()
            }

            VStack(spacing: 6) {
                BarcodeView(value: "14062023")
                    .frame(height: 56)
                Text("14062023")
                    .font(.appCaptionBold)
                    .monospacedDigit()
                    .tracking(1.5)
            }
            .padding(12)
            .background(Color(hex: "#E0A04A").opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
        }
        .foregroundStyle(.black)
        .padding(14)
        .frame(width: 250)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
        .rotationEffect(.degrees(-5))
        .padding(.top, 40)
    }
}

#Preview {
    MiniPassView()
}
