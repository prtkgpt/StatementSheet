import Foundation
import PDFKit
import Vision

#if canImport(UIKit)
import UIKit
#endif

/// Extracts text from scanned PDF pages using Apple Vision framework.
final class OCRStatementParser {

    func extractTextViaOCR(from document: PDFDocument) async throws -> String {
        var fullText = ""

        for pageIndex in 0..<document.pageCount {
            guard let page = document.page(at: pageIndex) else { continue }
            let pageText = try await ocrPage(page)
            fullText += pageText + "\n"
        }

        return fullText
    }

    private func ocrPage(_ page: PDFPage) async throws -> String {
        // Render PDF page to image
        let pageRect = page.bounds(for: .mediaBox)
        let scale: CGFloat = 2.0
        let imageSize = CGSize(width: pageRect.width * scale, height: pageRect.height * scale)

        let renderer = UIGraphicsImageRenderer(size: imageSize)
        let image = renderer.image { ctx in
            UIColor.white.set()
            ctx.fill(CGRect(origin: .zero, size: imageSize))
            ctx.cgContext.translateBy(x: 0, y: imageSize.height)
            ctx.cgContext.scaleBy(x: scale, y: -scale)
            page.draw(with: .mediaBox, to: ctx.cgContext)
        }

        guard let cgImage = image.cgImage else {
            throw ParsingError.ocrFailed("Could not render page to image")
        }

        return try await recognizeText(in: cgImage)
    }

    private func recognizeText(in image: CGImage) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: ParsingError.ocrFailed(error.localizedDescription))
                    return
                }

                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                // Sort by vertical position (top to bottom)
                let sorted = observations.sorted { $0.boundingBox.origin.y > $1.boundingBox.origin.y }
                let lines = sorted.compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: lines.joined(separator: "\n"))
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: ParsingError.ocrFailed(error.localizedDescription))
            }
        }
    }
}
