import Foundation
import Testing
@testable import Agrix

@MainActor
struct NetworkingTests {
    @Test func multipartBodyHasFieldsFileAndClosingBoundary() throws {
        var form = MultipartFormData(boundary: "XYZ")
        form.addField(name: "organs", value: "leaf")
        form.addFile(name: "images", fileName: "scan.jpg", mimeType: "image/jpeg", data: Data("JPEG".utf8))
        let body = try #require(String(data: form.finalized(), encoding: .utf8))

        #expect(form.contentType == "multipart/form-data; boundary=XYZ")
        #expect(body == """
        --XYZ\r
        Content-Disposition: form-data; name="organs"\r
        \r
        leaf\r
        --XYZ\r
        Content-Disposition: form-data; name="images"; filename="scan.jpg"\r
        Content-Type: image/jpeg\r
        \r
        JPEG\r
        --XYZ--\r

        """)
    }

    @Test func plantNetRequestHasQueryAndMultipartBody() throws {
        let request = PlantNetRequest.make(path: "diseases/identify", apiKey: "KEY", image: Data("img".utf8), organ: .leaf)
        let url = try #require(request.url)
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []

        #expect(url.path == "/v2/diseases/identify")
        #expect(request.httpMethod == "POST")
        #expect(items.contains(URLQueryItem(name: "api-key", value: "KEY")))
        #expect(items.contains(URLQueryItem(name: "nb-results", value: "3")))
        #expect(request.value(forHTTPHeaderField: "Content-Type")?.hasPrefix("multipart/form-data; boundary=") == true)
        let body = String(decoding: request.httpBody ?? Data(), as: UTF8.self)
        #expect(body.contains("name=\"organs\"\r\n\r\nleaf"))
        #expect(body.contains("name=\"images\"; filename=\"scan.jpg\""))
    }

    @Test func httpStatusesMapToUserFacingErrors() {
        #expect(APIError(status: 401, body: Data()) == .unauthorized)
        #expect(APIError(status: 404, body: Data()) == .notFound)
        #expect(APIError(status: 429, body: Data()) == .rateLimited)
        #expect(APIError(status: 400, body: Data()) == .badRequest)
        #expect(APIError(status: 503, body: Data()) == .server(503))
        let openMeteo = Data(#"{"error": true, "reason": "Latitude must be in range of -90 to 90°."}"#.utf8)
        #expect(APIError(status: 400, body: openMeteo) == .service("Latitude must be in range of -90 to 90°."))
    }
}
