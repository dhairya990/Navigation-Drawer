import Combine
import Foundation

@MainActor
final class SavedMatchesViewModel: ObservableObject {
    @Published private(set) var matches: [MatchSummary] = []
    
    private var cancellables = Set<AnyCancellable>()
    private var isBound = false
    
    init() {}
    
    func bindIfNeeded(to favorites: FavoritesStore) {
        guard isBound == false else { return }
        isBound = true
        
        favorites.$favorites
            .map { favorites in
                favorites.map {
                    MatchSummary(
                        id: $0.id,
                        name: $0.name,
                        location: $0.location,
                        category: $0.category
                    )
                }
            }
            .assign(to: &$matches)
    }
}

