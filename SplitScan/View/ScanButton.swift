//
//  ScanButton.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/12/26.
//

import SwiftUI
import PhotosUI

struct ScanButton: View {
    @Binding var draft: Receipt?

    @State private var selection: PhotosPickerItem?
    @State private var isScanning = false
    @State private var errorMessage: String?

    var body: some View {
        PhotosPicker(selection: $selection, matching: .images) {
            if isScanning {
                ProgressView()
            } else {
                Label("Scan Receipt", systemImage: "doc.text.viewfinder")
            }
        }
        .disabled(isScanning)
        .onChange(of: selection) { _, item in
            guard let item else { return }
            Task { await scan(item) }
        }
        .alert("Scan failed", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func scan(_ item: PhotosPickerItem) async {
        isScanning = true
        defer {
            isScanning = false
            selection = nil   // lets the same photo be picked again
        }

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let cgImage = image.cgImage else {
                errorMessage = "Could not load that photo."
                return
            }

            let lines = try await TextRecognizer.lines(
                in: cgImage,
                orientation: CGImagePropertyOrientation(image.imageOrientation)
            )
            let parsed = ReceiptParser.parse(lines: lines)

            guard !parsed.items.isEmpty else {
                errorMessage = "No items found. Try a clearer, straighter photo."
                return
            }
            draft = Receipt.draft(from: parsed)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
