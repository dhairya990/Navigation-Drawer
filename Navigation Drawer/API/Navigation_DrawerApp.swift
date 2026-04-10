//
//  Navigation_DrawerApp.swift
//  Navigation Drawer
//
//  Created by Dhairya bhardwaj on 10/04/26.
//

import SwiftUI

@main
struct Navigation_DrawerApp: App {
    private let persistence = PersistenceController.shared
    @StateObject private var favorites = FavoritesStore(context: PersistenceController.shared.viewContext)
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(favorites)
        }
    }
}
