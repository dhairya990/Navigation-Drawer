import Foundation

struct MatchSummary: Identifiable, Hashable {
    let id: String
    let name: String
    let location: String?
    let category: String?
}

enum FoursquareAPIError: LocalizedError {
    case invalidURL
    case missingOAuthToken
    case invalidResponse
    case httpStatus(Int)
    case decodeFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .missingOAuthToken: return "Missing Foursquare OAuth token."
        case .invalidResponse: return "Invalid server response."
        case .httpStatus(let code): return "Server returned HTTP \(code)."
        case .decodeFailed: return "Failed to parse response."
        }
    }
}

struct FoursquareClient {
    func searchVenues(lat: Double, lon: Double) async throws -> [MatchSummary] {
        let token = AppConfig.foursquareOAuthToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard token != "YOUR_TOKEN", token.isEmpty == false else {
            throw FoursquareAPIError.missingOAuthToken
        }
        
        var components = URLComponents(string: "https://api.foursquare.com/v2/venues/search")
        components?.queryItems = [
            URLQueryItem(name: "ll", value: "\(lat),\(lon)"),
            URLQueryItem(name: "oauth_token", value: token),
            URLQueryItem(name: "v", value: AppConfig.foursquareAPIVersion),
        ]
        guard let url = components?.url else { throw FoursquareAPIError.invalidURL }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw FoursquareAPIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw FoursquareAPIError.httpStatus(http.statusCode) }
        
        let decoder = JSONDecoder()
        guard let decoded = try? decoder.decode(FoursquareSearchResponse.self, from: data) else {
            throw FoursquareAPIError.decodeFailed
        }
        
        return decoded.response.venues.map { venue in
            MatchSummary(
                id: venue.id,
                name: venue.name,
                location: venue.location.formattedAddress?.first ?? venue.location.address,
                category: venue.categories.first?.name
            )
        }
    }
}

// MARK: - Codable models (subset)

private struct FoursquareSearchResponse: Codable {
    let response: Response
    
    struct Response: Codable {
        let venues: [Venue]
    }
}

private struct Venue: Codable {
    let id: String
    let name: String
    let location: VenueLocation
    let categories: [VenueCategory]
}

private struct VenueLocation: Codable {
    let address: String?
    let formattedAddress: [String]?
}

private struct VenueCategory: Codable {
    let name: String
}

