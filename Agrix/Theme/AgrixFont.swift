import SwiftUI

/// PublicSans type scale from the Flutter theme.
/// `relativeTo:` ties each size to a system text style, so every font scales with Dynamic Type.
extension Font {
    static let agrixDisplay = Font.custom("PublicSans-SemiBold", size: 32, relativeTo: .largeTitle)
    static let agrixTitle = Font.custom("PublicSans-SemiBold", size: 28, relativeTo: .title)
    static let agrixTitle2 = Font.custom("PublicSans-SemiBold", size: 22, relativeTo: .title2)
    static let agrixTitle3 = Font.custom("PublicSans-SemiBold", size: 18, relativeTo: .title3)
    static let agrixHeadline = Font.custom("PublicSans-SemiBold", size: 16, relativeTo: .headline)
    static let agrixBody = Font.custom("PublicSans-Regular", size: 16, relativeTo: .body)
    static let agrixCallout = Font.custom("PublicSans-Regular", size: 14, relativeTo: .subheadline)
    static let agrixCaption = Font.custom("PublicSans-Regular", size: 12, relativeTo: .caption)
    static let agrixLabel = Font.custom("PublicSans-SemiBold", size: 14, relativeTo: .subheadline)
}
