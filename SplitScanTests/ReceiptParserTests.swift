//
//  ReceiptParserTests.swift
//  SplitScanTests
//
//  Created by Gopal Kumar on 24/12/26.
//

import XCTest
@testable import SplitScan

final class ReceiptParserTests: XCTestCase {
    
    func testParsesSimpleReceipt() {
        let r = ReceiptParser.parse(lines: ["Cafe Delhi", "Pizza 200.00", "Naan 90.00", "SUBTOTAL 290.00", "GST 14.50", "TOTAL 304.50"])
        XCTAssertEqual(r.items.map(\.name), ["Pizza", "Naan"])
        XCTAssertEqual(r.items.map(\.priceCents), [20000, 9000])
        XCTAssertEqual(r.taxCents, 1450)
        XCTAssertEqual(r.printedTotalCents, 30450)
    }
    
    func testBlankLinesGiveEmptyReceipt() {
        let r = ReceiptParser.parse(lines: ["", "   "])
        XCTAssertTrue(r.items.isEmpty)
        XCTAssertEqual(r.taxCents, 0)
        XCTAssertNil(r.printedTotalCents)
    }
    
    func testBlankLineDoesNotStopParsing() {
        let r = ReceiptParser.parse(lines: ["Pizza 200.00", "", "Naan 90.00"])
        XCTAssertEqual(r.items.count, 2)
    }
    
    func testMultiWordItemName() {
        let r = ReceiptParser.parse(lines: ["Chicken Biryani 250.00"])
        XCTAssertEqual(r.items.map(\.name), ["Chicken Biryani"])
        XCTAssertEqual(r.items.map(\.priceCents), [25000])
    }
    
    func testPriceOnlyLineIsSkipped() {
        let r = ReceiptParser.parse(lines: ["250.00"])
        XCTAssertTrue(r.items.isEmpty)
    }
    
    func testIgnoredLines() {
        let r = ReceiptParser.parse(lines: ["Subtotal 290.00", "Cash 500.00", "Change 195.50"])
        XCTAssertTrue(r.items.isEmpty)
        XCTAssertNil(r.printedTotalCents)
    }
    
    func testMultiWordKeywords() {
        let r = ReceiptParser.parse(lines: ["Service Charge 10.00", "Grand Total 304.50"])
        XCTAssertEqual(r.taxCents, 1000)
        XCTAssertEqual(r.printedTotalCents, 30450)
        XCTAssertTrue(r.items.isEmpty)
    }
    
    func testSeparateTaxLinesAdd() {
        let r = ReceiptParser.parse(lines: ["CGST 7.25", "SGST 7.25"])
        XCTAssertEqual(r.taxCents, 1450)
    }
    
    func testTipLine() {
        let r = ReceiptParser.parse(lines: ["Tip 20.00"])
        XCTAssertEqual(r.tipCents, 2000)
    }
    
    func testKeywordInsideLongerWordStaysAnItem() {
        let r = ReceiptParser.parse(lines: ["Multipack Rice 100.00", "Private Room 500.00"])
        XCTAssertEqual(r.items.count, 2)
        XCTAssertEqual(r.tipCents, 0)
        XCTAssertEqual(r.taxCents, 0)
    }
    
    func testTotalInsideItemNameStaysAnItem() {
        let r = ReceiptParser.parse(lines: ["Total Nachos 120.00"])
        XCTAssertEqual(r.items.map(\.name), ["Total Nachos"])
        XCTAssertNil(r.printedTotalCents)
    }
    
    func testWholeNumberIsNotAPrice() {
        let r = ReceiptParser.parse(lines: ["Table 5", "Bill No 4521", "Guests 4"])
        XCTAssertTrue(r.items.isEmpty)
    }

    func testPriceWithThousandsSeparator() {
        let r = ReceiptParser.parse(lines: ["Thali Platter 1,250.00"])
        XCTAssertEqual(r.items.map(\.priceCents), [125000])
    }
    
    func testQuantitySplitsLineTotal() {
        let r = ReceiptParser.parse(lines: ["2 x Naan 90.00"])
        XCTAssertEqual(r.items.map(\.name), ["Naan", "Naan"])
        XCTAssertEqual(r.items.map(\.priceCents), [4500, 4500])
    }

    func testQuantityKeepsEveryCent() {
        let r = ReceiptParser.parse(lines: ["3 x Tea 100.00"])
        XCTAssertEqual(r.items.count, 3)
        XCTAssertEqual(r.items.map(\.priceCents).reduce(0, +), 10000)
        XCTAssertEqual(r.items.map(\.priceCents), [3334, 3333, 3333])
    }

    func testUppercaseXWorks() {
        let r = ReceiptParser.parse(lines: ["2 X Naan 90.00"])
        XCTAssertEqual(r.items.count, 2)
    }

    func testQuantityOfOneGivesOneItem() {
        let r = ReceiptParser.parse(lines: ["1 x Pizza 200.00"])
        XCTAssertEqual(r.items.map(\.name), ["Pizza"])
        XCTAssertEqual(r.items.map(\.priceCents), [20000])
    }

    func testNoQuantityStillOneItem() {
        let r = ReceiptParser.parse(lines: ["Naan 90.00"])
        XCTAssertEqual(r.items.count, 1)
    }

    func testLeadingNumberWithoutXIsPartOfTheName() {
        let r = ReceiptParser.parse(lines: ["7 Up 60.00", "12 Spring Rolls 150.00", "2 Naan 90.00"])
        XCTAssertEqual(r.items.map(\.name), ["7 Up", "12 Spring Rolls", "2 Naan"])
    }

    func testInvalidQuantityIsNotExpanded() {
        let r = ReceiptParser.parse(lines: ["0 x Naan 90.00", "5000 x Naan 90.00"])
        XCTAssertEqual(r.items.count, 2)
        XCTAssertEqual(r.items.map(\.name), ["0 x Naan", "5000 x Naan"])
    }
    
    func testTotalDifferenceIsZeroWhenMatching() {
        let r = ReceiptParser.parse(lines: ["1 x Pizza 200.00", "Service Charge 20.00", "Tip 10.00", "Total 230.00"])
        XCTAssertEqual(r.totalDifferenceCents, 0)
    }

    func testPositiveDifferenceWhenALineWasMissed() {
        let r = ReceiptParser.parse(lines: ["Pizza 200.00", "GST 20.00", "Total 320.00"])
        XCTAssertEqual(r.totalDifferenceCents, 10000)
    }

    func testNegativeDifferenceWhenParsedTooMuch() {
        let r = ReceiptParser.parse(lines: ["Pizza 200.00", "Naan 90.00", "Total 200.00"])
        XCTAssertEqual(r.totalDifferenceCents, -9000)
    }

    func testNoPrintedTotalGivesNil() {
        let r = ReceiptParser.parse(lines: ["Pizza 200.00", "GST 20.00"])
        XCTAssertNil(r.totalDifferenceCents)
    }

    func testQuantityLineKeepsEveryCent() {
        let r = ReceiptParser.parse(lines: ["3 x Tea 100.00", "Total 100.00"])
        XCTAssertEqual(r.totalDifferenceCents, 0)
    }
    
    func testCurrencySymbolIsStripped() {
        let r = ReceiptParser.parse(lines: ["COFFEE $2.50", "Naan ₹90.00"])
        XCTAssertEqual(r.items.map(\.priceCents), [250, 9000])
    }

    func testPlainPriceKeepsItsFirstDigit() {
        let r = ReceiptParser.parse(lines: ["Naan 250.00"])
        XCTAssertEqual(r.items.map(\.priceCents), [25000])
    }

    func testKeywordsWithColon() {
        let r = ReceiptParser.parse(lines: ["Subtotal: 200.00", "Tax: 10.00", "Grand Total: 210.00"])
        XCTAssertTrue(r.items.isEmpty)
        XCTAssertEqual(r.taxCents, 1000)
        XCTAssertEqual(r.printedTotalCents, 21000)
    }
}

