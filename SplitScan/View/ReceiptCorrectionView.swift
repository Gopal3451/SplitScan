//
//  ReceiptCorrectionView.swift
//  SplitScan
//
//  Created by Gopal Kumar on 19/12/26.
//

import SwiftUI
import SwiftData

struct ReceiptCorrectionView: View {
    @Bindable var receipt: Receipt
    @State private var newName = ""
    @State private var newPrice = ""

    // Passed to canAdd func
    private var trimmedName: String {
        newName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // To check empty names for disabling Add item
    private var canAdd: Bool {
        !trimmedName.isEmpty && Money.cents(from: newPrice) != nil
    }
    
    private var totalStatus: TotalCheckStatus {
        TotalCheck.status(forDifference: receipt.totalDifferenceCents)
    }

    private var statusColor: Color {
        switch totalStatus.level {
        case .ok: return Color.green
        case .warning: return Color.red
        case .neutral: return Color.secondary
        }
    }

    var body: some View {
        List {
            Section("Tax and tip") {
                LabeledContent("Tax") { MoneyField(cents: $receipt.taxCents) }
                LabeledContent("Tip") { MoneyField(cents: $receipt.tipCents) }
            }

            Section("Items") {
                ForEach(receipt.sortedItems) { item in
                    ItemEditRow(item: item)
                }
                .onDelete(perform: deleteItems)
            }
            
            Section("Total check") {
                LabeledContent("Printed total") {
                    OptionalMoneyField(cents: $receipt.printedTotalCents)
                }
                LabeledContent("Calculated total", value: Money.text(fromCents: receipt.calculatedTotalCents))
                Text(totalStatus.message)
                    .font(.footnote)
                    .foregroundStyle(statusColor)
            }

            Section("Add item") {
                TextField("Item name", text: $newName)
                TextField("Price", text: $newPrice)
                    .keyboardType(.decimalPad)
                Button("Add item", action: addItem)
                    .disabled(!canAdd)
            }
        }
        .navigationTitle("Edit Receipt")
    }

    private func addItem() {
        guard let cents = Money.cents(from: newPrice), !trimmedName.isEmpty else { return }
        receipt.addItem(name: trimmedName, priceCents: cents)
        newName = ""
        newPrice = ""
    }

    private func deleteItems(at offsets: IndexSet) {
        let sorted = receipt.sortedItems       // offsets refer to this order
        for index in offsets { receipt.removeItem(sorted[index]) }
    }
}

private struct ItemEditRow: View {
    @Bindable var item: ReceiptItem

    var body: some View {
        HStack {
            TextField("Item name", text: $item.name)
            MoneyField(cents: $item.priceCents)
                .frame(width: 100)
        }
    }
}

/// Text field that edits a cents value. Invalid text turns red and is not saved.
private struct MoneyField: View {
    @Binding var cents: Int
    @State private var text: String
    @State private var isValid = true

    init(cents: Binding<Int>) {
        self._cents = cents
        self._text = State(initialValue: Money.text(fromCents: cents.wrappedValue))
    }

    var body: some View {
        TextField("0.00", text: $text)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(isValid ? Color.primary : Color.red)
            .onChange(of: text) { _, newValue in
                if let value = Money.cents(from: newValue) {
                    cents = value
                    isValid = true
                } else {
                    isValid = false
                }
            }
    }
}

/// Like MoneyField, but empty text means "no value" (nil).
private struct OptionalMoneyField: View {
    @Binding var cents: Int?
    @State private var text: String
    @State private var isValid = true

    init(cents: Binding<Int?>) {
        self._cents = cents
        self._text = State(initialValue: cents.wrappedValue.map { Money.text(fromCents: $0) } ?? "")
    }

    var body: some View {
        TextField("Not found", text: $text)
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(isValid ? Color.primary : Color.red)
            .onChange(of: text) { _, newValue in
                let trimmed = newValue.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty {
                    cents = nil
                    isValid = true
                } else if let value = Money.cents(from: trimmed) {
                    cents = value
                    isValid = true
                } else {
                    isValid = false      // keep the old value, show red text
                }
            }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Receipt.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let receipt = Receipt(
        items: [
            ReceiptItem(name: "Pizza", priceCents: 45000),
            ReceiptItem(name: "Coke", priceCents: 9900),
            ReceiptItem(name: "Brownie", priceCents: 12050)
        ],
        taxCents: 3200,
        tipCents: 5000
    )
    container.mainContext.insert(receipt)

    return NavigationStack {
        ReceiptCorrectionView(receipt: receipt)
    }
    .modelContainer(container)
}
