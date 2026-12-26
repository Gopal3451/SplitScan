//
//  Money.swift
//  SplitScan
//
//  Created by Gopal Kumar on 19/12/26.
//

import Foundation

enum Money {
    /// "12.50" -> 1250, "12" -> 1200, "1,250.5" -> 125050. Returns nil if invalid.
    static func cents(from text: String) -> Int? {
        let cleaned = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: "")
        let parts = cleaned.split(separator: ".", omittingEmptySubsequences: false)
        guard !cleaned.isEmpty, parts.count <= 2 else { return nil }

        let whole = String(parts[0])
        let fraction = parts.count == 2 ? String(parts[1]) : ""

        func isDigits(_ s: String) -> Bool {
            s.allSatisfy { ("0"..."9").contains($0) }
        }
        guard isDigits(whole), isDigits(fraction),
              !(whole.isEmpty && fraction.isEmpty),
              whole.count <= 9, fraction.count <= 2 else { return nil }

        let wholeValue = whole.isEmpty ? 0 : Int(whole)!
        let fractionValue = Int(fraction.padding(toLength: 2, withPad: "0", startingAt: 0))!
        return wholeValue * 100 + fractionValue
    }

    /// 1250 -> "12.50"
    static func text(fromCents cents: Int) -> String {
        String(format: "%d.%02d", cents / 100, cents % 100)
    }
}
