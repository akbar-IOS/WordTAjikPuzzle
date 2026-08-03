//
//  WordTajikPuzzleApp.swift
//  WordTAjikPuzzle
//
//  SwiftUI app entry point. Owns the AppViewModel and seeds the environment.
//

import SwiftUI

@main
struct WordTajikPuzzleApp: App {
    @StateObject private var appVM = AppViewModel()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appVM)
        }
    }
}
