//
//  SplitView.swift
//  SplitScan
//
//  Created by Gopal Kumar on 13/12/26.
//

import SwiftUI
import SwiftData

struct ItemAssignmentView: View {
    
    @Bindable var receipt: Receipt
    @State private var newName = ""
    
    var body: some View {
        List {
            Section("People") {
                HStack {
                    TextField("Person name", text: $newName)
                    Button("Add", action: addPerson).buttonStyle(.borderless)
                }
                ForEach(receipt.sortedPeople) { person in
                        Text(person.name)
                    }
                    .onDelete(perform: removePeople)
            }
            
            Section("Items") {
                ForEach(receipt.sortedItems) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text(Double(item.priceCents) / 100,
                                 format: .currency(code: "INR"))
                        }
                        
                        
                        ScrollView(.horizontal) {
                            HStack {
                                ForEach(receipt.sortedPeople) { person in
                                    let isOn = item.assignedPersonIDs.contains(person.id)
                                    
                                    Button {
                                        toggle(person, for: item)
                                    } label :{
                                        Label(person.name, systemImage: isOn ? "checkmark.circle.fill" : "circle")
                                    }
                                    
                                    .buttonStyle(.borderless)
                                }
                            }
                        }
                        if !item.isAssigned(among: receipt.sortedPeople) {
                            Text("Nobody assigned")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            
            Section("Totals") {
                let people = receipt.sortedPeople
                let totals = SplitCalculator.personTotals(receipt: receipt, people: people)
                let unassigned = SplitCalculator.unassignedCents(receipt: receipt, people: people)
                
                if people.isEmpty {
                    Text("Add people to see totals")
                }
                ForEach(Array(zip(people, totals)), id: \.0.id) { person, cents in
                    LabeledContent(person.name) { money(cents) }
                }

                if unassigned > 0 {
                    LabeledContent("Unassigned") { money(unassigned) }
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Assign Items")
        .toolbar {
            NavigationLink("Edit") { ReceiptCorrectionView(receipt: receipt) }
        }
    }
    
    
    
    private func addPerson() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        receipt.addPerson(named: name)
        newName = ""
    }
    
    private func removePeople(at offsets: IndexSet) {
        let sorted = receipt.sortedPeople
        for index in offsets { receipt.removePerson(sorted[index]) }
    }
    
    private func toggle(_ person: Person, for item: ReceiptItem) {
        if item.assignedPersonIDs.contains(person.id) {
            item.assignedPersonIDs.remove(person.id)
        } else {
            item.assignedPersonIDs.insert(person.id)
        }
    }
    
    private func money(_ cents: Int) -> Text {
        Text(Double(cents) / 100, format: .currency(code: "INR"))
    }
}

private struct AssignmentPreviewHost: View {
    @Environment(\.modelContext) private var context
    @Query private var receipts: [Receipt]

    var body: some View {
        if let receipt = receipts.first {
            ItemAssignmentView(receipt: receipt)
        } else {
            Color.clear.onAppear {
                context.insert(Receipt(
                    items: [ReceiptItem(name: "Pizza", priceCents: 10000)],
                    taxCents: 0,
                    tipCents: 0
                ))
            }
        }
    }
}

#Preview {
    NavigationStack {
        AssignmentPreviewHost()
    }
    .modelContainer(for: Receipt.self, inMemory: true)
}
