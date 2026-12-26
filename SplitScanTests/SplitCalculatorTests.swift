//
//  SplitCalculatorTests.swift
//  SplitScanTests
//
//  Created by Gopal Kumar on 26/11/26.
//

import XCTest
@testable import SplitScan

final class SplitCalculatorTests: XCTestCase {

    // Basic case: an even split with one leftover cent, which goes to the first person on a tie.
    func testDistributeHundredCentsAmongThreeEqualWeights() {
        let result = SplitCalculator.distribute(cents: 100, weights: [1, 1, 1])
        XCTAssertEqual(result, [34, 33, 33])
        XCTAssertEqual(result.reduce(0, +), 100)
    }
    
    // Unequal weights where the fractions decide: the leftover cent goes to the third person, not the first.
    func testDistributeTenCentsWithWeights331() {
        let result = SplitCalculator.distribute(cents: 10, weights: [3, 3, 1])
        XCTAssertEqual(result, [4, 4, 2])
        XCTAssertEqual(result.reduce(0, +), 10)
    }
    
    // Weights divide the cents exactly, so there is no leftover and every share is whole.
    func testDistributeTenCentsWithWeights127() {
        let result = SplitCalculator.distribute(cents: 10, weights: [1, 2, 7])
        XCTAssertEqual(result, [1, 2, 7])
        XCTAssertEqual(result.reduce(0, +), 10)
    }
    
    // Two leftover cents with all remainders tied: list order decides, so the first two people get them.
    func testDistributeTwoCentsAmongThreeEqualWeights() {
        let result = SplitCalculator.distribute(cents: 2, weights: [1, 1, 1])
        XCTAssertEqual(result, [1, 1, 0])
        XCTAssertEqual(result.reduce(0, +), 2)
    }
    
    // Edge case: all weights are zero, so it falls back to an equal split instead of dividing by zero.
    func testDistributeTenCentsWithZeroWeights() {
        let result = SplitCalculator.distribute(cents: 10, weights: [0, 0, 0])
        XCTAssertEqual(result, [4, 3, 3])
        XCTAssertEqual(result.reduce(0, +),  10)
    }
    
    // Edge case: zero cents to split, so everyone gets 0 and nothing breaks.
    func testDistributeZeroCentsWithEqualWeights() {
        let result = SplitCalculator.distribute(cents: 0, weights: [1, 1, 1])
        XCTAssertEqual(result, [0, 0, 0])
        XCTAssertEqual(result.reduce(0, +), 0)
    }
    
    // Edge case: nobody to split among, so it returns an empty array instead of crashing.
    func testDistributeTenCentsWithEmptyWeights() {
        let result = SplitCalculator.distribute(cents: 10, weights: [])
        XCTAssertEqual(result, [])
        XCTAssertEqual(result.reduce(0, +), 0)
    }
    
    // Two leftover cents decided by the remainders: persons 2 and 0 have the largest, person 1 gets none.
    func testDistributeFiveCentsWithWeights124() {
        let result = SplitCalculator.distribute(cents: 5, weights: [1, 2, 4])
        XCTAssertEqual(result, [1, 1, 3])
        XCTAssertEqual(result.reduce(0, +), 5)
    }
    
    // Edge case: a single person receives the entire amount.
    func testDistributeTenCentsWithWeight10() {
        let result = SplitCalculator.distribute(cents: 10, weights: [10])
        XCTAssertEqual(result, [10])
        XCTAssertEqual(result.reduce(0, +), 10)
    }
    
    // Edge case: a zero-weight person never gets the leftover cent, and the tie between persons 1 and 2 goes to person 1.
    func testDistributeOneCentWithWeights011() {
        let result = SplitCalculator.distribute(cents: 1, weights: [0, 1, 1])
        XCTAssertEqual(result, [0, 1, 0])
        XCTAssertEqual(result.reduce(0, +), 1)
    }
    
    // A zero-weight person among others pays nothing, and the rest split evenly with no leftover.
    func testDistributeTenCentsWithWeights055() {
        let result = SplitCalculator.distribute(cents: 10, weights: [0, 5, 5])
        XCTAssertEqual(result, [0, 5, 5])
        XCTAssertEqual(result.reduce(0, +), 10)
    }
    
    // Broad safety check: for many amounts and weight sets, shares always sum to the total and match the number of people.
    func testDistributeAlwaysSumsToCents() {
        let weightSets: [[Int]] = [[1, 1, 1], [3, 3, 1], [1, 2, 7], [0, 5, 5], [0, 0, 0], [5], [1, 1, 1, 1, 1, 1, 1]]
        for weights in weightSets {
            for cents in 0...200 {
                let result = SplitCalculator.distribute(cents: cents, weights: weights)
                XCTAssertEqual(result.reduce(0, +), cents, "cents \(cents), weights \(weights)")
                XCTAssertEqual(result.count, weights.count)
            }
        }
    }
    
    // Mixed case: the largest remainder wins first, then a tie between persons 0 and 1 goes to the earlier one.
    func testDistributeFourCentsWithWeights115() {
        // total weight = 7
        // shares: 4, 4, 20
        // whole parts: 0, 0, 2   -> 2 given, 2 leftover
        // remainders:  4, 4, 6   -> person 2 first, then a tie between 0 and 1
        // tie goes to the earlier person (0) -> [1, 0, 3]
        let result = SplitCalculator.distribute(cents: 4, weights: [1, 1, 5])

        XCTAssertEqual(result, [1, 0, 3], "ties should go to the earlier person in the list")
        XCTAssertEqual(result.reduce(0, +), 4, "shares must add up to the total")
    }
    

    
    
}
