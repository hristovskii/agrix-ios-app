import UIKit

/// Shrinks photos before upload and storage.
enum ImagePreparer {
    /// Scales the photo so its longest side is at most `maxDimension` and encodes it as JPEG.
    /// Runs off the main actor because resizing a 12 MP camera photo takes noticeable time.
    @concurrent
    nonisolated static func jpegData(from image: UIImage, maxDimension: CGFloat = 1600, quality: CGFloat = 0.8) async -> Data? {
        let longestSide = max(image.size.width, image.size.height)
        guard longestSide > 0 else { return nil }
        let scale = min(1, maxDimension / longestSide)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: quality)
    }
}
