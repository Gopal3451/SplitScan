//
//  SplitScanTests.swift
//  SplitScanTests
//
//  Created by Gopal Kumar on 26/11/26.
//

import XCTest
@testable import SplitScan

final class MoneyTests: XCTestCase {
    func testValidInputs() {
        XCTAssertEqual(Money.cents(from: "12.50"), 1250)
        XCTAssertEqual(Money.cents(from: "12."), 1200)
        XCTAssertEqual(Money.cents(from: "12"), 1200)
        XCTAssertEqual(Money.cents(from: "12.5"), 1250)
        XCTAssertEqual(Money.cents(from: ".5"), 50)
        XCTAssertEqual(Money.cents(from: "1,250.00"), 125000)
        XCTAssertEqual(Money.cents(from: " 7 "), 700)
    }

    func testInvalidInputs() {
        XCTAssertNil(Money.cents(from: ""))
        XCTAssertNil(Money.cents(from: "abc"))
        XCTAssertNil(Money.cents(from: "12.505"))
        XCTAssertNil(Money.cents(from: "-5"))
        XCTAssertNil(Money.cents(from: "+5"))
        XCTAssertNil(Money.cents(from: "-5.00"))
        XCTAssertNil(Money.cents(from: "12 .50"))
        XCTAssertNil(Money.cents(from: "1.2.3"))
        XCTAssertNil(Money.cents(from: "."))
        XCTAssertNil(Money.cents(from: "-12.345"))
        XCTAssertNil(Money.cents(from: "1234567890"))
        XCTAssertNil(Money.cents(from: "        "))
    }

    func testTextRoundTrip() {
        XCTAssertEqual(Money.text(fromCents: 1250), "12.50")
        XCTAssertEqual(Money.text(fromCents: 5), "0.05")
        XCTAssertEqual(Money.text(fromCents: 0), "0.00")
        XCTAssertEqual(Money.cents(from: Money.text(fromCents: 99999)), 99999)
    }
}


