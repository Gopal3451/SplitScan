//
//  SplitCalculator.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import Foundation

class SplitCalculator {
    
    /// Splits `cents` among people in proportion to their `weights`.
    ///
    /// Example: 10 cents with weights [3, 3, 1] returns [4, 4, 2].
    ///
    /// Why it works this way:
    /// - Money is stored as whole cents (Int), so there are no decimal errors.
    /// - Integer division drops the fraction, so a few cents can be left over.
    /// - Those leftover cents are given out one at a time to the people whose
    ///   fractions were the largest (the "largest remainder method").
    /// - This guarantees the returned shares always add up to exactly `cents`.
    ///
    /// Used for sharing an item between people, and also for splitting tax and tip.
    static func distribute(cents: Int, weights: [Int]) -> [Int] {
        
        // No people means nothing to split. Return early, because an empty list would otherwise lead to a division by zero further down.
        guard !weights.isEmpty else { return [] }
        
        // A parameter is read-only in Swift, so we work on a changeable copy.
        var effectiveWeights = weights
        
        // The sum of all weights. It is the denominator for every share.
        var totalWeight = weights.reduce(0, +)
        
        // If every weight is 0, dividing by the total would crash the app.
        // An equal split is the fairest fallback, which means weight 1 each.
        if totalWeight == 0 {
            effectiveWeights = Array(repeating: 1, count: weights.count)
            totalWeight = weights.count // Three people with weight 1 each add up to 3.
        }
        
        // results[i] will hold the whole cents for person i.
        var results: [Int] = []
        
        // remainders[i] holds person i's leftover fraction, kept as a whole number (the numerator over totalWeight). Same positions as `results`, so index i always refers to the same person in both arrays.
        var remainders: [Int] = []
        
        for w in effectiveWeights {
            // Multiply first, then divide, so everything stays in whole numbers.
            // The exact share would be share / totalWeight, with a fraction.
            let share = cents * w
            
            // Whole cents this person definitely gets (the fraction is dropped).
            results.append(share / totalWeight)
            
            // What was dropped, as a count out of totalWeight.
            // A bigger remainder means a bigger lost fraction of a cent.
            remainders.append(share % totalWeight)
        }
        
        // Cents not yet given to anyone because of the dropped fractions.
        let leftover = cents - results.reduce(0, +)
        
        // Person numbers (0, 1, 2, ...) sorted into the order they should
        // receive an extra cent. `remainders.indices` is just 0, 1, 2, ...
        // The closure answers: "should person a come before person b?"
        let order = remainders.indices.sorted { a, b in
            // If the two remainders differ, the larger remainder goes first,
            // because that person lost the most when the fraction was dropped.
            if remainders[a] != remainders[b] {
                return remainders[a] > remainders[b]
            }
            
            // On a tie, whoever is earlier in the list goes first.
            // This makes the result predictable and repeatable.
            return a < b
        }
        
        // Give one extra cent to each of the first `leftover` people in line.
        // `prefix(leftover)` takes just that many from the front of `order`.
        for index in order.prefix(leftover) {
            results[index] += 1
        }
        
        // The shares now add up to exactly `cents`.
        return results
    }
    
    /// Returns each person's final amount in cents, in the same order as `people`.
    static func personTotals(receipt: Receipt, people: [Person]) -> [Int] {
        
        // One running subtotal per person. Position i here is person i in `people`.
        var subtotals = Array(repeating: 0, count: people.count)
        
        for item in receipt.items {
            
            // Positions (in `people`) of everyone sharing this item.
            // Looping over `people` gives a fixed order, unlike the unordered Set of IDs.
            // An assigned ID that is not in `people` (a deleted person) is ignored.
            let sharingIndexes = people.indices.filter { index in
                item.assignedPersonIDs.contains(people[index].id)
            }
            
            // Nobody is assigned to this item, so it is not charged to anyone.
            guard !sharingIndexes.isEmpty else { continue }
            
            // An equal split: every sharing person has weight 1.
            let weights = Array(repeating: 1, count: sharingIndexes.count)
            let shares = distribute(cents: item.priceCents, weights: weights)
            
            // shares[position] belongs to the person at sharingIndexes[position].
            for (position, personIndex) in sharingIndexes.enumerated() {
                subtotals[personIndex] += shares[position]
            }
        }
        
        // Tax and tip are split in proportion to each person's subtotal.
        guard subtotals.reduce(0, +) != 0 else { return Array(repeating: 0, count: people.count)}
        let taxShares = distribute(cents: receipt.taxCents, weights: subtotals)
        let tipShares = distribute(cents: receipt.tipCents, weights: subtotals)
        
        // Final amount for each person: subtotal + tax share + tip share.
        return people.indices.map { index in
            subtotals[index] + taxShares[index] + tipShares[index]
        }
    }
    
    static func unassignedCents(receipt: Receipt, people: [Person]) -> Int {
        var total = 0
        
        for item in receipt.items {
            let sharingIndexes = people.indices.filter { index in
                item.assignedPersonIDs.contains(people[index].id)
            }
            
            if sharingIndexes.isEmpty { total += item.priceCents }
        }
        return total
    }
}
