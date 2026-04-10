import CoreData

@objc(FavoriteMatch)
final class FavoriteMatch: NSManagedObject {
    static let entityName = "FavoriteMatch"
    
    @NSManaged var id: String
    @NSManaged var name: String
    @NSManaged var location: String?
    @NSManaged var category: String?
    @NSManaged var createdAt: Date
}

