//
//  ScanReviewView.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/12/26.
//

import SwiftUI
import SwiftData

struct ScanReviewView: View {
    @State private var draft: Receipt
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    
    init(receipt: Receipt) {
        _draft = State(initialValue: receipt)
    }
    
    var body: some View {
        NavigationStack {
            ReceiptCorrectionView(receipt: draft)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            modelContext.insert(draft)
                            dismiss()
                        }
                        .disabled(draft.items.isEmpty)
                    }
                }
        }
        
    }
}

