import Observation
import UIKit

/// Runs one identification: prepare the photo, call the right service, publish the draft result.
@Observable
final class ScanViewModel {
    enum Phase {
        case idle
        /// Waiting for the user to confirm the photo, so a bad one does not cost an identification.
        case previewing(UIImage)
        case identifying(UIImage)
        case failed(String)
    }

    var kind: ScanKind = .plant
    var organ: Organ = .auto
    private(set) var phase = Phase.idle
    /// Set when identification succeeds; drives navigation to the result screen.
    var draft: ScanDraft?

    private var lastImage: UIImage?
    private var task: Task<Void, Never>?

    var isIdentifying: Bool {
        if case .identifying = phase { return true }
        return false
    }

    func preview(_ image: UIImage) {
        phase = .previewing(image)
    }

    func identify(_ image: UIImage, using container: AppContainer) {
        task?.cancel()
        lastImage = image
        phase = .identifying(image)
        // Capture the choices now so changing the pickers mid-request cannot mix them up.
        let kind = kind
        let organ = organ

        task = Task {
            do {
                guard let jpeg = await ImagePreparer.jpegData(from: image) else { throw APIError.badRequest }
                let source = await container.identificationSource()
                let matches = switch kind {
                case .plant: try await container.plantIdentifier(for: source).identify(image: jpeg, organ: organ)
                case .disease: try await container.diseaseIdentifier(for: source).identify(image: jpeg, organ: organ)
                }
                guard !matches.isEmpty else { throw APIError.notFound }
                draft = ScanDraft(
                    kind: kind,
                    organ: organ,
                    imageData: jpeg,
                    matches: matches.sorted { $0.score > $1.score },
                    usedMock: source.isDemo
                )
                phase = .idle
            } catch is CancellationError {
                phase = .idle
            } catch {
                phase = .failed(error.localizedDescription)
            }
        }
    }

    func retry(using container: AppContainer) {
        guard let lastImage else { return }
        identify(lastImage, using: container)
    }

    /// Shows an error that happened before identification started (e.g. an unreadable photo).
    func fail(_ message: String) {
        phase = .failed(message)
    }

    func cancel() {
        task?.cancel()
        phase = .idle
    }
}
