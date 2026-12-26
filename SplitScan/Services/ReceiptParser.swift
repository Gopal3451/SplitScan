//
//  Parser.swift
//  SplitScan
//
//  Created by Gopal Kumar on 24/12/26.
//

import Foundation

struct ParsedReceipt {
    var items: [ParsedItem] = []
    var taxCents = 0
    var tipCents = 0
    var printedTotalCents: Int?
    
    var itemsCents: Int {
        items.reduce(0) { $0 + $1.priceCents }
    }
    
    /// printed total minus calculated total, in cents.
    /// 0 = match, nil = the receipt has no printed total to compare with.
    var totalDifferenceCents: Int? {
        TotalCheck.differenceCents(
            itemsCents: itemsCents,
            taxCents: taxCents,
            tipCents: tipCents,
            printedTotalCents: printedTotalCents
        )
    }
}

struct ParsedItem {
    var name: String
    var priceCents: Int
}

enum ReceiptParser {
    private static let ignoredNames: Set<String> = ["subtotal", "sub total", "cash", "change", "paid", "card"]
    private static let taxWords: Set<String> = ["gst", "cgst", "sgst", "igst", "vat", "tax"]
    private static let tipWords: Set<String> = ["tip", "gratuity"]
    private static let quantityMarkers: Set<String> = ["x", "X", "×"]
    private static let maxQuantity = 50

    /// ["2", "x", "Naan"] -> (2, "Naan"). Returns nil if there is no valid quantity.
    private static func splitQuantity(from nameWords: [String]) -> (quantity: Int, name: String)? {
        guard nameWords.count >= 3,
              let quantity = Int(nameWords[0]),
              (1...maxQuantity).contains(quantity),
              quantityMarkers.contains(nameWords[1]) else { return nil }
        return (quantity, nameWords.dropFirst(2).joined(separator: " "))
    }
    
    static func parse(lines: [String]) -> ParsedReceipt {
        var result = ParsedReceipt()

        for line in lines {
            let pieces = line.split(whereSeparator: \.isWhitespace).map(String.init)

            // Need at least a name piece and a price piece.
            guard pieces.count >= 2,
                  var priceText = pieces.last else { continue }
            if priceText.first?.isCurrencySymbol == true {
                priceText.removeFirst()
            }
            
            guard priceText.contains("."),
            let price = Money.cents(from: priceText) else { continue }

            let nameWords = Array(pieces.dropLast())
            let name = pieces.dropLast().joined(separator: " ")
            let lowerName = name.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ": "))
            let words = lowerName.split(separator: " ").map(String.init)

            guard !ignoredNames.contains(lowerName) else { continue }

            if lowerName == "total" || lowerName == "grand total" {
                result.printedTotalCents = price
            } else if words.contains(where: taxWords.contains) || lowerName.contains("service charge") {
                result.taxCents += price
            } else if words.contains(where: tipWords.contains) {
                result.tipCents += price
            } else if let parsed = splitQuantity(from: nameWords) {
                let shares = SplitCalculator.distribute(cents: price, weights: Array(repeating: 1, count: parsed.quantity))
                for share in shares {
                    result.items.append(ParsedItem(name: parsed.name, priceCents: share))
                }
            } else {
                result.items.append(ParsedItem(name: name, priceCents: price))
            }
        }
        return result
    }
}
