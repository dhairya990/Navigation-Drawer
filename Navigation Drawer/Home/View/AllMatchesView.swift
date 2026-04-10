import SwiftUI

struct AllMatchesView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel = AllMatchesViewModel()
    
    var body: some View {
        Group {
            if viewModel.isLoading, viewModel.matches.isEmpty {
                ProgressView("Loading matches…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage, viewModel.matches.isEmpty {
                VStack(spacing: 12) {
                    Text(error)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    
                    Button("Retry") {
                        Task { await viewModel.load() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.matches) { match in
                    MatchRow(
                        match: match,
                        isSaved: favorites.isFavorite(id: match.id),
                        onToggleSaved: { favorites.toggleFavorite(match: match) }
                    )
                }
                .listStyle(.plain)
                .refreshable {
                    await viewModel.load()
                }
            }
        }
        .task {
            if viewModel.matches.isEmpty {
                await viewModel.load()
            }
        }
    }
}

#Preview {
    let persistence = PersistenceController(inMemory: true)
    AllMatchesView()
        .environmentObject(FavoritesStore(context: persistence.viewContext))
}

