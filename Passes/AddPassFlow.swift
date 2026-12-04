//
//  AddPassFlow.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI
import SwiftData

struct AddPassFlow: View {
    @State private var showForm = false
    @State private var number = ""
    @State private var type = "code128"

    var body: some View {
        if showForm {
            AddPassView(startNumber: number, startType: type)
        } else {
            ScanView(
                onFound: { foundNumber, foundType in
                    number = foundNumber
                    type = foundType
                    showForm = true
                },
                onTypeInstead: {
                    showForm = true
                }
            )
        }
    }
}

#Preview {
    AddPassFlow()
        .modelContainer(for: Pass.self, inMemory: true)
}
