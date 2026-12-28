//
//  ScanButton.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/12/26.
//

import SwiftUI
import PhotosUI
import VisionKit

struct ScanButton: View {
    @Binding var draft: Receipt?

    @State private var selection: PhotosPickerItem?
    @State private var showCamera = false
    @State private var captured: UIImage?
    @State private var isScanning = false
    @State private var errorMessage: String?

    var body: some View {
        Button {
            showCamera = true
        } label: {
            if isScanning {
                ProgressView()
            } else {
                Label("Camera", systemImage: "camera")
            }
        }
        .disabled(isScanning || !VNDocumentCameraViewController.isSupported)
        .fullScreenCover(isPresented: $showCamera, onDismiss: {
            guard let image = captured else { return }
            captured = nil
            Task { await scan(image) }
        }) {
            DocumentCamera { image in
                captured = image
                showCamera = false
            }
            .ignoresSafeArea()
        }
        .alert("Scan failed", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "")
        }

        PhotosPicker(selection: $selection, matching: .images) {
            Label("Photo Library", systemImage: "photo")
        }
        .disabled(isScanning)
        .onChange(of: selection) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { selection = nil }
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            errorMessage = "Could not load that photo."
            return
        }
        await scan(image)
    }

    private func scan(_ image: UIImage) async {
        guard let cgImage = image.cgImage else {
            errorMessage = "Could not read that image."
            return
        }
        isScanning = true
        defer { isScanning = false }

        do {
            let lines = try await TextRecognizer.lines(
                in: cgImage,
                orientation: CGImagePropertyOrientation(image.imageOrientation)
            )
            let parsed = ReceiptParser.parse(lines: RupeeFix.repair(lines))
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
