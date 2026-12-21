import Foundation

/// Sends a request and decodes the JSON response. Every HTTP or transport failure becomes an `APIError`.
struct APIClient {
    var session: URLSession = .shared

    func send<Response: Decodable>(_ request: URLRequest, as type: Response.Type = Response.self) async throws -> Response {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            // The view went away; let the cancellation propagate instead of showing an error.
            throw CancellationError()
        } catch {
            throw APIError.network
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw APIError(status: status, body: data)
        }
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
