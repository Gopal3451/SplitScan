//
//  ReceiptSplitTests.swift
//  SplitScanTests
//
//  Created by Gopal Kumar on 26/11/26.
//

import XCTest
@testable import SplitScan
import SwiftData

final class ReceiptSplitTests: XCTestCase {

    func testTotalForTwoPeopleWithSharedAndSoloItems() {
        let alice = Person(id: UUID(), name: "Alice")
        let bob = Person(id: UUID(), name: "Bob")
        
        let pizza = ReceiptItem(id: UUID(), name: "Pizza", priceCents: 200, assignedPersonIDs: [alice.id])
        let cake = ReceiptItem(id: UUID(), name: "Cake", priceCents: 100, assignedPersonIDs: [bob.id])
        let receipt = Receipt(items: [pizza, cake], taxCents: 18, tipCents: 15)
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: [alice, bob])
        XCTAssertEqual(result, [222, 111])
        XCTAssertEqual(result.reduce(0, +), 333)
    }
    
    func testSharedItemAmongThreePeopleGivesLeftoverCentToFirstPerson() {
        let alice = Person(id: UUID(), name: "Alice")
        let bob = Person(id: UUID(), name: "Bob")
        let gopal = Person(id: UUID(), name: "Gopal")
        
        let biryani = ReceiptItem(id: UUID(), name: "Biryani", priceCents: 100, assignedPersonIDs: [alice.id, bob.id, gopal.id])
        let receipt = Receipt(items: [biryani], taxCents: 18, tipCents: 9)
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: [alice, bob, gopal])
        XCTAssertEqual(result, [43, 42, 42])
        XCTAssertEqual(result.reduce(0, +), 127)
    }
    
    func testAssignedToOnePersonChargesOnlyThatPerson() {
        let alice = Person(id: UUID(), name: "Alice")
        let bob = Person(id: UUID(), name: "Bob")
        let gopal = Person(id: UUID(), name: "Gopal")
        
        let cake = ReceiptItem(id: UUID(), name: "Cake", priceCents: 100, assignedPersonIDs: [bob.id])
        let receipt = Receipt(items: [cake], taxCents: 36, tipCents: 0)
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: [alice, bob, gopal])
        XCTAssertEqual(result, [0, 136, 0])
        XCTAssertEqual(result.reduce(0, +), 136)
    }
    
    func testUnassignedItemIsNotChargedToAnyoneIsReportedSeparately() {
        let alice = Person(id: UUID(), name: "Alice")
        let bob = Person(id: UUID(), name: "Bob")
        let john = Person(id: UUID(), name: "John")
        
        let biryani = ReceiptItem(id: UUID(), name: "Biryani", priceCents: 100, assignedPersonIDs: [alice.id, bob.id, john.id])
        let cake = ReceiptItem(id: UUID(), name: "Cake", priceCents: 100, assignedPersonIDs: [])
        let receipt = Receipt(items: [biryani, cake], taxCents: 18, tipCents: 9)
        let itemsTotal = receipt.items.reduce(0) { $0 + $1.priceCents }
        let expectedTotal = itemsTotal + receipt.taxCents + receipt.tipCents
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: [alice, bob, john])
        let unassignedCents = SplitCalculator.unassignedCents(receipt: receipt, people: [alice, bob, john])
        
        XCTAssertEqual(result, [43, 42, 42])
        XCTAssertEqual(result.reduce(0, +), 127)
        
        XCTAssertEqual(unassignedCents, 100)
        XCTAssertEqual(result.reduce(0, +) + unassignedCents, expectedTotal)
    }
    
    func testPersonWithNoItemsPayNoTaxOrTip() {
        let alice = Person(id: UUID(), name: "Alice")
        let bob = Person(id: UUID(), name: "Bob")
        let john = Person(id: UUID(), name: "John")
        
        let biryani = ReceiptItem(id: UUID(), name: "Biryani", priceCents: 100, assignedPersonIDs: [alice.id, john.id])
        let cake = ReceiptItem(id: UUID(), name: "Cake", priceCents: 200, assignedPersonIDs: [alice.id, john.id])
        let receipt = Receipt(items: [biryani, cake], taxCents: 18, tipCents: 9)
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: [alice, bob, john])
        XCTAssertEqual(result, [164, 0, 163])
        XCTAssertEqual(result.reduce(0, +), 327)
        
    }
    
    func testPersonTotalsAlwaysSumToReceiptTotal() {
        let alice = Person(id: UUID(), name: "Alice")
            let bob = Person(id: UUID(), name: "Bob")
            let john = Person(id: UUID(), name: "John")
            let people = [alice, bob, john]

            let items = [
                ReceiptItem(id: UUID(), name: "Biryani", priceCents: 101, assignedPersonIDs: [alice.id, bob.id, john.id]),
                ReceiptItem(id: UUID(), name: "Cake", priceCents: 77, assignedPersonIDs: [bob.id, john.id]),
                ReceiptItem(id: UUID(), name: "Tea", priceCents: 33, assignedPersonIDs: [john.id])
            ]
            let itemsTotal = items.reduce(0) { $0 + $1.priceCents }

            let taxAndTipCases = [(0, 0), (1, 1), (17, 29), (99, 101), (1000, 333)]

            for (tax, tip) in taxAndTipCases {
                let receipt = Receipt(items: items, taxCents: tax, tipCents: tip)
                let result = SplitCalculator.personTotals(receipt: receipt, people: people)

                XCTAssertEqual(result.reduce(0, +), itemsTotal + tax + tip,
                               "Totals do not add up for tax \(tax), tip \(tip)")
            }
    }
    
    func testNobodyAssignedChargesNoOneAndReportsItemAsUnassigned() {
        let gopal = Person(id: UUID(), name: "Gopal")
        let john = Person(id: UUID(), name: "John")
        let bob = Person(id: UUID(), name: "Bob")
        let people = [gopal, john, bob]
        
        
        let pizza = ReceiptItem(id: UUID(), name: "Pizza", priceCents: 100, assignedPersonIDs: [])
        let receipt = Receipt(items: [pizza], taxCents: 30, tipCents: 0)
        
        let result = SplitCalculator.personTotals(receipt: receipt, people: people)
        let unassignedCents = SplitCalculator.unassignedCents(receipt: receipt, people: people)
        
        XCTAssertEqual(result, [0, 0, 0])
        XCTAssertEqual(unassignedCents, 100)
    }
    
    func testAddingPersonWithNoItemsLeavesOthersUnchanged() {
        let gopal = Person(id: UUID(), name: "Gopal")
        let john = Person(id: UUID(), name: "John")
        
        let pizza = ReceiptItem(id: UUID(), name: "Pizza", priceCents: 100, assignedPersonIDs: [gopal.id, john.id])
        let receipt = Receipt(items: [pizza], taxCents: 20, tipCents: 20)
        
        let before = SplitCalculator.personTotals(receipt: receipt, people: [gopal, john])
        
        let bob = Person(id: UUID(), name: "Bob")
        let after = SplitCalculator.personTotals(receipt: receipt, people: [gopal, john, bob])
        
        XCTAssertEqual(before[0], after[0])
        XCTAssertEqual(before[1], after[1])
        XCTAssertEqual(after[2], 0)
    }
    
    func testAddPersonJoinsNoItems() throws {
        let container = try ModelContainer(
            for: Receipt.self, Person.self, ReceiptItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = ModelContext(container)

        let pizza = ReceiptItem(name: "Pizza", priceCents: 100)
        let receipt = Receipt(items: [pizza], taxCents: 0, tipCents: 0)
        context.insert(receipt)

        let gopal = receipt.addPerson(named: "Gopal")
        pizza.assignedPersonIDs.insert(gopal.id)

        let bob = receipt.addPerson(named: "Bob")

        XCTAssertEqual(pizza.assignedPersonIDs, [gopal.id])
        XCTAssertFalse(pizza.assignedPersonIDs.contains(bob.id))
    }
    
    func testRemovingPersonClearsTheirIDAndReportsItemUnassigned() {
        let alice = Person(name: "Alice")
        let bob = Person(name: "Bob")
        let pizza = ReceiptItem(name: "Pizza", priceCents: 200, assignedPersonIDs: [alice.id, bob.id])
        let cake = ReceiptItem(name: "Cake", priceCents: 100, assignedPersonIDs: [bob.id])
        let receipt = Receipt(items: [pizza, cake], people: [alice, bob], taxCents: 0, tipCents: 0)

        receipt.removePerson(bob)

        XCTAssertEqual(receipt.people.count, 1)
        XCTAssertEqual(pizza.assignedPersonIDs, [alice.id])
        XCTAssertTrue(cake.assignedPersonIDs.isEmpty)
        XCTAssertEqual(SplitCalculator.unassignedCents(receipt: receipt, people: receipt.sortedPeople), 100)
    }

    func testAddItemStartsUnassignedAndSortsLast() {
        let receipt = Receipt(items: [ReceiptItem(name: "Pizza", priceCents: 200)], taxCents: 0, tipCents: 0)
        let added = receipt.addItem(name: "Coke", priceCents: 50)

        XCTAssertTrue(added.assignedPersonIDs.isEmpty)
        XCTAssertEqual(receipt.sortedItems.last?.name, "Coke")
    }

    func testRemoveItemTakesItOutOfReceipt() {
        let pizza = ReceiptItem(name: "Pizza", priceCents: 200)
        let receipt = Receipt(items: [pizza], taxCents: 0, tipCents: 0)

        receipt.removeItem(pizza)

        XCTAssertTrue(receipt.items.isEmpty)
    }
    
    func testDraftFromParsedReceiptCopiesEverything() {
        let parsed = ParsedReceipt(
            items: [ParsedItem(name: "Pizza", priceCents: 20000), ParsedItem(name: "Naan", priceCents: 9000)],
            taxCents: 1450,
            tipCents: 0,
            printedTotalCents: 30450
        )
        let draft = Receipt.draft(from: parsed)

        XCTAssertEqual(draft.sortedItems.map(\.name), ["Pizza", "Naan"])
        XCTAssertEqual(draft.sortedItems.map(\.priceCents), [20000, 9000])
        XCTAssertEqual(draft.taxCents, 1450)
        XCTAssertEqual(draft.printedTotalCents, 30450)
        XCTAssertTrue(draft.sortedItems.allSatisfy { $0.assignedPersonIDs.isEmpty })
    }
    
    func testReceiptTotalDifferenceUsesItsOwnValues() {
        let receipt = Receipt(
            items: [ReceiptItem(name: "Pizza", priceCents: 20000), ReceiptItem(name: "Naan", priceCents: 9000)],
            taxCents: 1450, tipCents: 0, printedTotalCents: 30450
        )
        XCTAssertEqual(receipt.calculatedTotalCents, 30450)
        XCTAssertEqual(receipt.totalDifferenceCents, 0)

        receipt.printedTotalCents = nil
        XCTAssertNil(receipt.totalDifferenceCents)

        receipt.addItem(name: "Tea", priceCents: 1000)
        receipt.printedTotalCents = 30450
        XCTAssertEqual(receipt.totalDifferenceCents, -1000)
    }
}
