//
//  MostUsedPlaceholder.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct MostUsedPlaceholder: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Most used")
                .font(.appCaption)
                .foregroundStyle(Color.appBlue)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.appBlue.opacity(0.16), in: Capsule())

            Text("Your Pass")
                .font(.appDisplay)
                .foregroundStyle(Color.appBlue)
                .padding(.top, 50)

            Label("Open a pass to see it here", systemImage: "hand.tap")
                .font(.appCaption)
                .foregroundStyle(Color.appBlue)
                .frame(height: 44)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appBlue.opacity(colorScheme == .dark ? 0.24 : 0.10),
                    in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview("Light") {
    MostUsedPlaceholder()
        .padding()
}

#Preview("Dark") {
    MostUsedPlaceholder()
        .padding()
        .preferredColorScheme(.dark)
}
