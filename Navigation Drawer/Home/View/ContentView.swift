//
//  ContentView.swift
//  Navigation Drawer
//
//  Created by Dhairya bhardwaj on 10/04/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        DrawerContainerView()
    }
}

#Preview {
    let persistence = PersistenceController(inMemory: true)
    ContentView()
        .environmentObject(FavoritesStore(context: persistence.viewContext))
}
