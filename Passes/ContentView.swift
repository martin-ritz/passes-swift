//
//  ContentView.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("appearance") private var appearance = "system"
    
    @AppStorage("showWelcome") private var showWelcome = true
    
    @State private var query = ""
    @State private var fileToImport: ImportedFile?
    @State private var openFailed = false

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }
    
    //v1.2 fix below, delete for 1.3
    @Environment(\.modelContext) private var modelContext
    @AppStorage("didRepairCodeTypes") private var didRepairCodeTypes = false
    //v1.2 fix above, delete for 1.3

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                HomeView()
            }
            Tab("Passes", systemImage: "wallet.pass") {
                PassesView()
            }
            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
            Tab(role: .search) {
                NavigationStack {
                    SearchView(query: query)
                        .searchable(text: $query, prompt: "Search through passes and notes...")
                }
            }
        }
        .tint(.primary)
        .tabViewSearchActivation(.searchTabSelection)
        .font(.appBody)
        .environment(\.symbolVariants, .none)
        .preferredColorScheme(colorScheme)
        .fullScreenCover(isPresented: $showWelcome) {
            WelcomeView()
        
        }
        // A .passes file was tapped in Messages, Files, AirDrop…
        .onOpenURL { url in
            if let file = try? PassesFile.read(from: url) {
                fileToImport = ImportedFile(file: file)
            } else {
                openFailed = true
            }
        }
        
        //v1.2 fix below, delete for 1.3
        .task {
            guard !didRepairCodeTypes else { return }
            OneTimeFixes.repairCodeTypes(in: modelContext)
            didRepairCodeTypes = true
        }
        //v1.2 fix above, delete for 1.3
        
        .sheet(item: $fileToImport) { item in
            ImportPassesView(file: item.file)
        }
        .alert("Couldn't open this file", isPresented: $openFailed) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("It isn't a Passes file, or it's damaged.")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Pass.self, PassPhoto.self], inMemory: true)
}
