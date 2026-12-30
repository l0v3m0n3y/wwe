import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension URLSession {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        return try await withCheckedThrowingContinuation { continuation in
            let task = self.dataTask(with: request) { data, response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let data = data, let response = response {
                    continuation.resume(returning: (data, response))
                } else {
                    continuation.resume(throwing: URLError(.unknown))
                }
            }
            task.resume()
        }
    }
}

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

@MainActor
public class WWE{
    private let api = "https://www.wwe.com/api"
    private let superstar = "https://www.wwe.com/superstar"
    private let search = "https://search.wwe.com/api"
    private let vod = "https://vod.wwe.com/v1"
    private let shop = "https://shop.wwe.com/content"
    private let lookup = "https://lookup.wwe.com"
    private var headers: [String: String]
    
    public init() {
        self.headers = [
        "Connection":"keep-alive",
        "Accept-Encoding":"deflate, zstd",
        "Accept-Language":"en-US,en;q=0.9",
        "User-Agent":"Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36"
        ]

    }
    private func fetchJSON(from urlString: String,method: HTTPMethod = .get,body: Data? = nil,queryParameters: [String: String]? = nil) async throws -> Any {
        var urlComponents = URLComponents(string: urlString)
        if let queryParameters = queryParameters {
            urlComponents?.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = urlComponents?.url else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.allHTTPHeaderFields = headers
        if let body = body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }
    
    public func getTalentSuperstar() async throws -> Any {
        return try await fetchJSON(from: "\(superstar)/talent")
    }

    public func getEntitlementInfo(entitlementId: Int) async throws -> Any {
        return try await fetchJSON(from: "\(vod)/entitlement/\(entitlementId)")
    }

    public func searchByTerm(term: String,subLevel: Int = 1) async throws -> Any {
        let parameters: [String: String] = [
            "device": "web",
            "term": term,
            "country": "in",
            "sub_level": String(subLevel)
        ]
        return try await fetchJSON(from: "\(search)/v1/search",queryParameters: parameters)
    }

    public func getHighlightVideos(videoId: Int,playlistId: Int = 0) async throws -> Any {
        return try await fetchJSON(from: "\(api)/highlight-videos/\(videoId)/\(playlistId)")
    }

    public func getFeaturedVideos(videoId: Int,playlistId: Int = 0) async throws -> Any {
        return try await fetchJSON(from: "\(api)/featured-videos/\(videoId)/\(playlistId)")
    }

    public func getGalleryImages(nodeId: Int,itemsPerPage: Int = 14,offset: Int = 0,itemsOffset: Int = 0) async throws -> Any {
        return try await fetchJSON(from: "\(api)/gallery/\(nodeId)/\(itemsPerPage)/\(offset)/\(itemsOffset)")
    }

    public func getGalleryRelated(nodeId: Int,itemsPerPage: Int = 14,itemsOffset: Int = 0) async throws -> Any {
        return try await fetchJSON(from: "\(api)/gallery-related/\(nodeId)/\(itemsPerPage)/\(itemsOffset)")
    }

    public func getVideoPlaylist(videoId: Int, playlistId: Int = 0, playlistOffset: Int = 0, parentPlaylistId: Int = 0, videoOffset: Int = 0) async throws -> Any {
        return try await fetchJSON(from: "\(api)/video-playlist/\(videoId)/\(playlistId)/\(playlistOffset)/\(parentPlaylistId)/\(videoOffset)")
    }
    
    public func getShopPage(version: String = "v1798372018",xFrgSt: Int = 515529,locale: String = "en-US") async throws -> Any {
        return try await fetchJSON(from: "\(shop)/nav/\(version)/\(xFrgSt)/\(locale).json")
    }
    
    public func searchPlace(place: String, searchId: Int = 625917069) async throws -> Any {
        return try await fetchJSON(from: "\(api)/places/autocomplete/\(place)/\(searchId)")
    }

    public func getPlaceById(placeId: String, searchId: Int = 625917069) async throws -> Any {
        return try await fetchJSON(from: "\(api)/places/details/\(placeId)/address_component,geometry/\(searchId)")
    }

    public func getMyIpLookup() async throws -> Any {
        return try await fetchJSON(from: "\(lookup)/geo")
    }
}
