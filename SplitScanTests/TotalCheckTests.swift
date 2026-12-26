//
//  TotalCheckTests.swift
//  SplitScanTests
//
//  Created by Gopal Kumar on 25/12/26.
//

import Foundation
import XCTest
@testable import SplitScan

final class TotalCheckTests: XCTestCase {

    // MARK: - The arithmetic

    func testDifferenceIsNilWithoutPrintedTotal() {
        let d = TotalCheck.differenceCents(itemsCents: 20000, taxCents: 2000, tipCents: 1000, printedTotalCents: nil)
        XCTAssertNil(d)
    }

    func testDifferenceIsZeroWhenItMatches() {
        let d = TotalCheck.differenceCents(itemsCents: 20000, taxCents: 2000, tipCents: 1000, printedTotalCents: 23000)
        XCTAssertEqual(d, 0)
    }

    func testDifferenceIsPositiveWhenPrintedTotalIsHigher() {
        let d = TotalCheck.differenceCents(itemsCents: 20000, taxCents: 2000, tipCents: 0, printedTotalCents: 32000)
        XCTAssertEqual(d, 10000)
    }

    func testDifferenceIsNegativeWhenPrintedTotalIsLower() {
        let d = TotalCheck.differenceCents(itemsCents: 29000, taxCents: 0, tipCents: 0, printedTotalCents: 20000)
        XCTAssertEqual(d, -9000)
    }

    func testTaxAndTipAreIncludedInTheCalculatedTotal() {
        let withoutTaxAndTip = TotalCheck.differenceCents(itemsCents: 20000, taxCents: 0, tipCents: 0, printedTotalCents: 23000)
        XCTAssertEqual(withoutTaxAndTip, 3000)
    }

    func testParsedReceiptUsesTheSameArithmetic() {
        let parsed = ParsedReceipt(
            items: [ParsedItem(name: "Pizza", priceCents: 20000)],
            taxCents: 2000,
            tipCents: 1000,
            printedTotalCents: 24000
        )
        let direct = TotalCheck.differenceCents(itemsCents: 20000, taxCents: 2000, tipCents: 1000, printedTotalCents: 24000)
        XCTAssertEqual(parsed.totalDifferenceCents, direct)
    }

    // MARK: - The message

    func testNilGivesNeutralMessageAskingForPrintedTotal() {
        let status = TotalCheck.status(forDifference: nil)
        XCTAssertEqual(status.level, .neutral)
        XCTAssertTrue(status.message.lowercased().contains("printed total"))
    }

    func testZeroGivesGreenMatchMessage() {
        let status = TotalCheck.status(forDifference: 0)
        XCTAssertEqual(status.level, .ok)
    }

    func testPositiveDifferenceWarnsAndShowsTheAmount() {
        let status = TotalCheck.status(forDifference: 10000)
        XCTAssertEqual(status.level, .warning)
        XCTAssertTrue(status.message.contains("100.00"))
    }

    func testNegativeDifferenceWarnsAndShowsTheAmountWithoutMinusSign() {
        let status = TotalCheck.status(forDifference: -9000)
        XCTAssertEqual(status.level, .warning)
        XCTAssertTrue(status.message.contains("90.00"))
        XCTAssertFalse(status.message.contains("-"))
    }

    func testPositiveAndNegativeMessagesAreDifferent() {
        let positive = TotalCheck.status(forDifference: 5000).message
        let negative = TotalCheck.status(forDifference: -5000).message
        XCTAssertNotEqual(positive, negative)
    }

    func testSmallAmountsKeepTwoDecimals() {
        let status = TotalCheck.status(forDifference: 5)
        XCTAssertTrue(status.message.contains("0.05"))
    }
    
    func testCalculatedCentsAddsItemsTaxAndTip() {
        XCTAssertEqual(TotalCheck.calculatedCents(itemsCents: 20000, taxCents: 2000, tipCents: 1000), 23000)
    }
}
