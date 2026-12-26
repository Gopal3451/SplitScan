//
//  Recognizer.swift
//  SplitScan
//
//  Created by Gopal Kumar on 24/12/26.
//

import Foundation
import UIKit
import Vision

nonisolated enum TextRecognizer {
    static func lines(in image: CGImage,
                      orientation: CGImagePropertyOrientation = .up) async throws -> [String] {
        try await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            try VNImageRequestHandler(cgImage: image, orientation: orientation)
                .perform([request])
            return rows(from: request.results ?? [])
        }.value
    }

    private static func rows(from observations: [VNRecognizedTextObservation]) -> [String] {
        // Vision's origin is bottom-left, so a larger y is higher on the page
        let sorted = observations.sorted { $0.boundingBox.midY > $1.boundingBox.midY }
        var rows: [[VNRecognizedTextObservation]] = []

        for item in sorted {
            if let first = rows.last?.first,
               abs(first.boundingBox.midY - item.boundingBox.midY) < first.boundingBox.height * 0.5 {
                rows[rows.count - 1].append(item)
            } else {
                rows.append([item])
            }
        }

        return rows.map { row in
            row.sorted { $0.boundingBox.minX < $1.boundingBox.minX }
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: " ")
        }
    }
}

