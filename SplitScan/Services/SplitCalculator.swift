//
//  SplitCalculator.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import Foundation

class SplitCalculator {
    
    /// Splits `cents` among people in proportion to their `weights`.
    /// Example: 10 cents with weights [3, 3, 1] returns [4, 4, 2].
    /// Used for sharing an item between people, and also for splitting tax and tip.
    static func distribute(cents: Int, weights: [Int]) -> [Int] {
        
        guard !weights.isEmpty else { return [] }
        
        var effectiveWeights = weights
        
        var totalWeight = weights.reduce(0, +)
        
        if totalWeight == 0 {
            effectiveWeights = Array(repeating: 1, count: weights.count)
            totalWeight = weights.count 
        }
        
        // results[i] will hold the whole cents for person i.
        var results: [Int] = []
        
        // remainders[i] holds person i's leftover fraction, kept as a whole number (the numerator over totalWeight). Same positions as `results`, so index i always refers to the same person in both arrays.
        var remainders: [Int] = []
        
        for w in effectiveWeights {
            let share = cents * w
            
            results.append(share / totalWeight)
            
            remainders.append(share % totalWeight)
        }
        
        let leftover = cents - results.reduce(0, +)
        let order = remainders.indices.sorted { a, b in
            if remainders[a] != remainders[b] {
                return remainders[a] > remainders[b]
            }
            
            return a < b
        }
        
        for index in order.prefix(leftover) {
            results[index] += 1
        }
        
        return results
    }
    
    static func personTotals(receipt: Receipt, people: [Person]) -> [Int] {
        
        var subtotals = Array(repeating: 0, count: people.count)
        
        for item in receipt.items {
            
            let sharingIndexes = people.indices.filter { index in
                item.assignedPersonIDs.contains(people[index].id)
            }
            
            guard !sharingIndexes.isEmpty else { continue }
            
            let weights = Array(repeating: 1, count: sharingIndexes.count)
            let shares = distribute(cents: item.priceCents, weights: weights)
            
            for (position, personIndex) in sharingIndexes.enumerated() {
                subtotals[personIndex] += shares[position]
            }
        }
        
        guard subtotals.reduce(0, +) != 0 else { return Array(repeating: 0, count: people.count)}
        let taxShares = distribute(cents: receipt.taxCents, weights: subtotals)
        let tipShares = distribute(cents: receipt.tipCents, weights: subtotals)
        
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
