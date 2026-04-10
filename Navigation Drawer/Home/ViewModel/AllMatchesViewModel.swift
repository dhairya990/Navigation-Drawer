import Foundation
import Combine

@MainActor
final class AllMatchesViewModel: ObservableObject {
    @Published private(set) var matches: [MatchSummary] = []
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let client: FoursquareClient
    
    init(client: FoursquareClient = FoursquareClient()) {
        self.client = client
    }
    
    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            matches = try await client.searchVenues(
                lat: AppConfig.defaultLatitude,
                lon: AppConfig.defaultLongitude
            )
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            matches = []
        }
    }
}

