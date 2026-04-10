import SwiftUI

struct SavedMatchesView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel = SavedMatchesViewModel()
    
    var body: some View {
        let saved = viewModel.matches
        
        Group {
            if saved.isEmpty {
                ContentUnavailableView(
                    "No Saved Matches",
                    systemImage: "star",
                    description: Text("Tap the star on a match to save it.")
                )
                .padding()
            } else {
                List {
                    ForEach(saved) { summary in
                        MatchRow(
                            match: summary,
                            isSaved: true,
                            onToggleSaved: { favorites.remove(id: summary.id) }
                        )
                    }
                }
                .listStyle(.plain)
            }
        }
        .onAppear {
            viewModel.bindIfNeeded(to: favorites)
        }
    }
}

#Preview {
    let persistence = PersistenceController(inMemory: true)
    let store = FavoritesStore(context: persistence.viewContext)
    store.add(match: MatchSummary(id: "1", name: "Example", location: "NYC", category: "Cafe"))
    
    return SavedMatchesView()
        .environmentObject(store)
}

