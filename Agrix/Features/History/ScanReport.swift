import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// A saved scan as a one-page PDF. The file is only made when the user picks where to share it.
nonisolated struct ScanReport: Transferable, Sendable {
    let isDisease: Bool
    let title: String
    let date: Date
    let organ: String
    let location: String?
    let imageData: Data
    let matches: [IdentificationMatch]
    let care: DiseaseCare?
    let analysis: [AnalysisSection]
    let notes: String
    let usedMock: Bool

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { report in
            SentTransferredFile(try await report.writePDF())
        }
    }

    @MainActor
    func writePDF() throws -> URL {
        let safeTitle = title.components(separatedBy: CharacterSet(charactersIn: "/\\:")).joined(separator: "-")
        let url = URL.temporaryDirectory.appending(path: "Agrix - \(safeTitle).pdf")
        var isWritten = false
        ImageRenderer(content: ScanReportPage(report: self)).render { size, draw in
            // At least A4; taller when long notes need it, so nothing is cut off.
            var page = CGRect(x: 0, y: 0, width: size.width, height: max(size.height, ScanReportPage.a4Height))
            guard let context = CGContext(url as CFURL, mediaBox: &page, nil) else { return }
            context.beginPDFPage(nil)
            context.translateBy(x: 0, y: page.height - size.height)
            draw(context)
            context.endPDFPage()
            context.closePDF()
            isWritten = true
        }
        guard isWritten else { throw CocoaError(.fileWriteUnknown) }
        return url
    }
}

extension ScanReport {
    @MainActor
    init(scan: ScanRecord) {
        isDisease = scan.kind == .disease
        title = scan.topMatch?.title ?? String(localized: "Scan")
        date = scan.createdAt
        organ = scan.organ.title
        location = scan.coordinate.map { String(format: "%.4f, %.4f", $0.latitude, $0.longitude) }
        imageData = scan.imageData
        matches = IdentificationMatch.displayed(scan.matches)
        analysis = scan.analysis
        care = isDisease ? scan.topMatch.flatMap { match in
            scan.analysis.isEmpty || DiseaseCareGuide.hasSpecificCare(forEPPOCode: match.subtitle)
                ? DiseaseCareGuide.care(forEPPOCode: match.subtitle) : nil
        } : nil
        notes = scan.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        usedMock = scan.usedMock
    }
}

/// Fixed-size page layout: paper does not follow the reader's Dynamic Type or dark mode.
private struct ScanReportPage: View {
    static let a4Height: CGFloat = 842
    private static let a4Width: CGFloat = 595

    let report: ScanReport

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.sm) {
                Image("Logo").resizable().scaledToFit().frame(width: 32, height: 32)
                Text("Agrix").font(.agrixTitle3).foregroundStyle(Color.agrixPrimary)
                Spacer()
                Text(report.date.formatted(date: .long, time: .shortened)).font(.agrixCallout)
            }
            Divider()
            Text(report.isDisease ? "Disease report" : "Plant report").font(.agrixTitle2)
            HStack(alignment: .top, spacing: Spacing.md) {
                Image(uiImage: UIImage(data: report.imageData) ?? UIImage())
                    .resizable().scaledToFill()
                    .frame(width: 200, height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Plant part: \(report.organ)")
                    if let location = report.location { Text("Location: \(location)") }
                    if report.usedMock {
                        Text("Demo result from sample data, not an analysis of this photo.").font(.agrixLabel)
                    }
                }
                .font(.agrixCallout)
            }
            section(report.isDisease ? "Possible diseases" : "Top matches") {
                ForEach(report.matches, id: \.self) { match in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.md) {
                        Text(match.score, format: .percent.precision(.fractionLength(0)))
                            .font(.agrixLabel).frame(width: 44, alignment: .leading)
                        Text(match.isUncertain ? String(localized: "\(match.title) (uncertain)") : match.title)
                        Spacer()
                        Text(match.subtitle).foregroundStyle(Color.agrixTextSecondary)
                    }
                }
            }
            if let care = report.care {
                section("Treatment") { Text(care.treatment) }
                section("Prevention") { Text(care.prevention) }
            }
            if !report.analysis.isEmpty {
                section(report.usedMock ? "AI analysis (sample text)" : "AI analysis by Google Gemini, may contain mistakes") {
                    ForEach(report.analysis, id: \.topic) { part in
                        Text("\(Text(part.title).font(.agrixLabel)): \(part.text)")
                    }
                }
            }
            if !report.notes.isEmpty {
                section("My notes") { Text(report.notes) }
            }
            Text("Results are estimates. Confirm important decisions with an agronomist.")
                .font(.agrixCaption).foregroundStyle(Color.agrixTextSecondary)
        }
        .foregroundStyle(Color.agrixTextPrimary)
        .padding(40)
        .frame(width: Self.a4Width, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background(.white)
        .environment(\.dynamicTypeSize, .large)
        .environment(\.colorScheme, .light)
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).font(.agrixHeadline)
            content().font(.agrixCallout)
        }
    }
}
