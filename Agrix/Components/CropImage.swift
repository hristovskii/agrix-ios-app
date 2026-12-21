import SwiftUI

/// A crop's photo: the bundled asset when there is one, otherwise the remote URL through Kingfisher.
struct CropImage: View {
    let crop: Crop

    var body: some View {
        if let name = crop.localImageName {
            Image(name)
                .resizable()
                .scaledToFill()
        } else {
            RemoteImage(url: crop.remoteImageURL.flatMap(URL.init(string:)))
        }
    }
}
