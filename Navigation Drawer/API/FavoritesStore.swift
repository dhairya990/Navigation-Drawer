import CoreData
import Combine
import Foundation

@MainActor
final class FavoritesStore: ObservableObject {
    @Published private(set) var favorites: [FavoriteMatch] = []
    @Published private(set) var favoriteIDs: Set<String> = []
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
        refresh()
    }
    
    func refresh() {
        let request = NSFetchRequest<FavoriteMatch>(entityName: FavoriteMatch.entityName)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        do {
            let results = try context.fetch(request)
            favorites = results
            favoriteIDs = Set(results.map(\.id))
        } catch {
            favorites = []
            favoriteIDs = []
            assertionFailure("Failed to fetch favorites: \(error)")
        }
    }
    
    func isFavorite(id: String) -> Bool {
        favoriteIDs.contains(id)
    }
    
    func toggleFavorite(match: MatchSummary) {
        if isFavorite(id: match.id) {
            remove(id: match.id)
        } else {
            add(match: match)
        }
    }
    
    func add(match: MatchSummary) {
        let request = NSFetchRequest<FavoriteMatch>(entityName: FavoriteMatch.entityName)
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", match.id)
        
        do {
            if let _ = try context.fetch(request).first {
                refresh()
                return
            }
        } catch {
            // fallthrough; we'll attempt insert
        }
        
        let entity = NSEntityDescription.entity(forEntityName: FavoriteMatch.entityName, in: context)!
        let fav = FavoriteMatch(entity: entity, insertInto: context)
        fav.id = match.id
        fav.name = match.name
        fav.location = match.location
        fav.category = match.category
        fav.createdAt = Date()
        
        do {
            try context.save()
            refresh()
        } catch {
            context.rollback()
            assertionFailure("Failed to add favorite: \(error)")
        }
    }
    
    func remove(id: String) {
        let request = NSFetchRequest<FavoriteMatch>(entityName: FavoriteMatch.entityName)
        request.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            let matches = try context.fetch(request)
            matches.forEach { context.delete($0) }
            try context.save()
            refresh()
        } catch {
            context.rollback()
            assertionFailure("Failed to remove favorite: \(error)")
        }
    }
}

