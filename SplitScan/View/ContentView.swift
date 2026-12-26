//
//  ContentView.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var receipts: [Receipt]
    @State private var draft: Receipt?

    var body: some View {
        NavigationStack {
            List{
                ForEach(receipts) { receipt in
                    NavigationLink {
                        ItemAssignmentView(receipt: receipt)
                    } label: {
                        VStack(alignment: .leading) {
                            Text("\(receipt.items.count) items")
                                .font(.headline)
                            
                            ForEach(receipt.sortedItems) { item in
                                HStack {
                                    Text(item.name)
                                    Spacer()
                                    Text(Double(item.priceCents) / 100,
                                         format: .currency(code: "INR"))
                                }
                            }
                        }
                    }
                }
                .onDelete { offsets in
                    for index in offsets {
                        context.delete(receipts[index])
                    }
                }
            }
            .navigationTitle("Receipts")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Link("Privacy", destination: URL(string: "https://github.com/Gopal3451/SplitScan/blob/main/PRIVACY.md")!)
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    ScanButton(draft: $draft)
                    Button("Add Manually", systemImage: "plus") {
                    draft = Receipt.draft(from: ReceiptParser.parse(lines: []))
                    }
                }
            }
            .sheet(item: $draft) { receipt in
                ScanReviewView(receipt: receipt)
            }
            .overlay {
                if receipts.isEmpty {
                    ContentUnavailableView(
                        "No Receipts",
                        systemImage: "receipt",
                        description: Text("Scan a receipt or add one manually.")
                    )
                }
            }
        }
    }

}

#Preview {
    ContentView()
        .modelContainer(for: Receipt.self, inMemory: true)
}
