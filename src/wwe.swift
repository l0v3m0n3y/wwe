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

@MainActor
public class WWE{
    private let api = "https://www.wwe.com/api"
    private let superstar = "https://www.wwe.com/superstar"
    private let search = "https://search.wwe.com/api"
    private let vod = "https://vod.wwe.com/v1"
    private var headers: [String: String]
    
    public init() {
        self.headers = [
        "Connection":"keep-alive",
        "Accept-Encoding":"deflate, zstd",
        "Accept-Language":"en-US,en;q=0.9",
        "User-Agent":"Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36"
        ]

    }

    public func getTalentSuperstar() async throws -> Any {
        let urlString = "\(superstar)/talent"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getEntitlementInfo(entitlementId: Int) async throws -> Any {
        let urlString = "\(vod)/entitlement/\(entitlementId)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func searchByTerm(term: String,subLevel: Int = 1) async throws -> Any {
        guard var components = URLComponents(string: "\(search)/v1/search") else {
            throw URLError(.badURL)
        }
        components.queryItems = [
            URLQueryItem(name: "device", value: "web"),
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "country", value: "in"),
            URLQueryItem(name: "sub_level", value: String(subLevel))
        ]
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getHighlightVideos(videoId: Int,playlistId: Int = 0) async throws -> Any {
        let urlString = "\(api)/highlight-videos/\(videoId)/\(playlistId)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getFeaturedVideos(videoId: Int,playlistId: Int = 0) async throws -> Any {
        let urlString = "\(api)/featured-videos/\(videoId)/\(playlistId)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getGalleryRelated(nodeId: Int,itemsPerPage: Int = 14,itemsOffset: Int = 0) async throws -> Any {
        let urlString = "\(api)/gallery-related/\(nodeId)/\(itemsPerPage)/\(itemsOffset)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getVideoPlaylist(videoId: Int, playlistId: Int = 0, playlistOffset: Int = 0, parentPlaylistId: Int = 0, videoOffset: Int = 0) async throws -> Any {
        let urlString = "\(api)/video-playlist/\(videoId)/\(playlistId)/\(playlistOffset)/\(parentPlaylistId)/\(videoOffset)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }
}
