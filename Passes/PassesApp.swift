//
//  PassesApp.swift
//  Passes
//
//  Created by Martin Ritz on 25.11.2026.
//

import SwiftUI
import SwiftData

@main
struct PassesApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var appLock = AppLock()

    init() {
        if let large = UIFont(name: "Archivo-Bold", size: 34) {
            UINavigationBar.appearance().largeTitleTextAttributes = [.font: large, .kern: -1]
        }
        if let inline = UIFont(name: "Archivo-SemiBold", size: 17) {
            UINavigationBar.appearance().titleTextAttributes = [.font: inline]
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onChange(of: scenePhase, initial: true) { _, phase in
                    appLock.sceneChanged(to: phase)
                }
        }
        .modelContainer(for: [Pass.self, PassPhoto.self])
    }
}
