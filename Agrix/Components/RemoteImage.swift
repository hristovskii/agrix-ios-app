import Kingfisher
import SwiftUI

// [REQ-6] 3rd-party library: Kingfisher downloads, downsamples and caches remote images
struct RemoteImage: View {
    let url: URL?

    var body: some View {
        KFImage(url)
            .placeholder {
                // Shown while loading and when the download fails.
                ZStack {
                    Color.agrixSurfaceAlt
                    Image(systemName: "photo")
                        .foregroundStyle(Color.agrixTextMuted)
                }
            }
            // Decode at display size instead of full resolution to keep memory low.
            .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 600, height: 600)))
            .fade(duration: 0.25)
            .resizable()
            .scaledToFill()
    }
}
