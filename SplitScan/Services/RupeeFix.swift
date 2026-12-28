//
//  RupeeFix.swift
//  SplitScan
//
//  Created by Gopal Kumar on 27/12/26.
//

import Foundation

enum RupeeFix {
    static func repair(_ lines: [String]) -> [String] {
        var cleaned: [String] = []
        var suspects: [(index: Int, fixed: String)] = []

        for line in lines {
            var pieces = line.split(whereSeparator: \.isWhitespace).map(String.init)
            guard let raw = pieces.last, raw.contains(".") else {
                cleaned.append(line)
                continue
            }
            // Remove a leading symbol such as $ or ·
            let price = String(raw.drop { !$0.isNumber && $0 != "-" })
            pieces[pieces.count - 1] = price
            let newLine = pieces.joined(separator: " ")
            cleaned.append(newLine)

            // A price with no symbol, starting with 7 or 2, may hide a ₹
            let digits = price.prefix { $0 != "." }.filter(\.isNumber).count
            guard price == raw, price.hasPrefix("7") || price.hasPrefix("2"),
                  digits > 1, matters(newLine) else { continue }
            pieces[pieces.count - 1] = String(price.dropFirst())
            suspects.append((cleaned.count - 1, pieces.joined(separator: " ")))
        }

        let original = ReceiptParser.parse(lines: cleaned)
        guard let difference = original.totalDifferenceCents, difference != 0,
              (1...12).contains(suspects.count) else { return cleaned }

        var answers: [String: [String]] = [:]
        for mask in 1..<(1 << suspects.count) {
            var attempt = cleaned
            for (bit, suspect) in suspects.enumerated() where mask & (1 << bit) != 0 {
                attempt[suspect.index] = suspect.fixed
            }
            let result = ReceiptParser.parse(lines: attempt)
            if result.totalDifferenceCents == 0 {
                let key = "\(result.items.map(\.priceCents)) \(result.taxCents) \(result.tipCents)"
                answers[key] = attempt
            }
        }
        // Repair only when there is exactly one possible answer
        return answers.count == 1 ? answers.values.first! : cleaned
    }

    private static func matters(_ line: String) -> Bool {
        let r = ReceiptParser.parse(lines: [line])
        return !r.items.isEmpty || r.taxCents > 0 || r.tipCents > 0 || r.printedTotalCents != nil
    }
}
