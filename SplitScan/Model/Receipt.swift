//
//  ReceiptModel.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import Foundation
import SwiftData

@Model
final class Person {
    var id: UUID
    var name: String
    var sortIndex: Int = 0
    var receipt: Receipt?
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

@Model
final class ReceiptItem {
    var id: UUID
    var name: String
    var priceCents: Int
    var assignedPersonIDs: Set<UUID>  // storing IDs, not Person copies
    var sortIndex: Int = 0
    var receipt: Receipt?
    
    init(id: UUID = UUID(), name: String, priceCents: Int, assignedPersonIDs: Set<UUID> = []) {
        self.id = id
        self.name = name
        self.priceCents = priceCents
        self.assignedPersonIDs = assignedPersonIDs
    }
}

@Model
final class Receipt {
    // Deleting a Receipt deletes its items (not the reverse); inverse links items <-> item.receipt.
    @Relationship(deleteRule: .cascade, inverse: \ReceiptItem.receipt)
    var items: [ReceiptItem] = []
    
    @Relationship(deleteRule: .cascade, inverse: \Person.receipt)
    var people: [Person] = []
    
    var taxCents: Int
    var tipCents: Int
    var printedTotalCents: Int?  // from OCR, used only to cross-check
    
    // SwiftData doesn't keep array order, so always read these
    var sortedItems: [ReceiptItem] { items.sorted { $0.sortIndex < $1.sortIndex } }
    var sortedPeople: [Person] { people.sorted { $0.sortIndex < $1.sortIndex } }
    
    
    init(items: [ReceiptItem], people: [Person] = [], taxCents: Int, tipCents: Int, printedTotalCents: Int? = nil) {
        self.taxCents = taxCents
        self.tipCents = tipCents
        self.printedTotalCents = printedTotalCents
        
        for (index, item) in items.enumerated() { item.sortIndex = index }
        for (index, person) in people.enumerated() { person.sortIndex = index }
        self.items = items
        self.people = people
    }
}

//  didn't add 'quantity of items' field so that '2 x item' gets stored as 2 different items so that one item can go to one person who had that
// Initially the set holds ids of all persons for newly created items

extension Receipt {
    @discardableResult
    func addPerson(named name: String) -> Person {
        let person = Person(name: name)
        person.sortIndex = (people.map(\.sortIndex).max() ?? -1) + 1
        people.append(person)
        // New person joins no items. The user ticks items by hand.
        
        return person
    }
    
    /// Removes the person and clears their ID from every item.
    func removePerson(_ person: Person) {
        for item in items { item.assignedPersonIDs.remove(person.id) }
        people.removeAll { $0.id == person.id }
        person.modelContext?.delete(person)   // nil in unit tests, which is fine
    }
    
    /// New items start with nobody assigned (same rule as new people).
    @discardableResult
    func addItem(name: String, priceCents: Int) -> ReceiptItem {
        let item = ReceiptItem(name: name, priceCents: priceCents)
        item.sortIndex = (items.map(\.sortIndex).max() ?? -1) + 1
        items.append(item)
        return item
    }
    
    func removeItem(_ item: ReceiptItem) {
        items.removeAll { $0.id == item.id }
        item.modelContext?.delete(item)
    }
    
    static func draft(from parsed: ParsedReceipt) -> Receipt {
        let items = parsed.items.map { ReceiptItem(name: $0.name, priceCents: $0.priceCents)}
        return Receipt(items: items, taxCents: parsed.taxCents, tipCents: parsed.tipCents, printedTotalCents: parsed.printedTotalCents)
    }
    
    var itemsCents: Int {
        items.reduce(0) { $0 + $1.priceCents }
    }

    var calculatedTotalCents: Int {
        TotalCheck.calculatedCents(itemsCents: itemsCents, taxCents: taxCents, tipCents: tipCents)
    }

    var totalDifferenceCents: Int? {
        TotalCheck.differenceCents(
            itemsCents: itemsCents,
            taxCents: taxCents,
            tipCents: tipCents,
            printedTotalCents: printedTotalCents
        )
    }
}

extension ReceiptItem {
    /// One definition of "assigned": at least one CURRENT person is on it.
    func isAssigned(among people: [Person]) -> Bool {
        people.contains { assignedPersonIDs.contains($0.id) }
    }
}


