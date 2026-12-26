//
//  TotalCheck.swift
//  SplitScan
//
//  Created by Gopal Kumar on 25/12/26.
//

import Foundation

nonisolated struct TotalCheckStatus {
    enum Level { case ok, warning, neutral }
    let message: String
    let level: Level
}

nonisolated enum TotalCheck {
    /// printed total minus calculated total, in cents.
    /// 0 = match. Positive = items are less than the printed total.
    /// Negative = items are more than the printed total.
    /// nil = no printed total, so nothing to compare with.
    
    static func calculatedCents(itemsCents: Int, taxCents: Int, tipCents: Int) -> Int {
        itemsCents + taxCents + tipCents
    }
    
    static func differenceCents(itemsCents: Int, taxCents: Int, tipCents: Int, printedTotalCents: Int?) -> Int? {
        guard let printed = printedTotalCents else { return nil }
        return printed - calculatedCents(itemsCents: itemsCents, taxCents: taxCents, tipCents: tipCents)
    }
    
    static func status(forDifference difference: Int?) -> TotalCheckStatus {
        guard let difference else {
            return TotalCheckStatus(message: "No printed total found. Enter it to check.", level: .neutral
            )
        }
        if difference == 0 {
            return TotalCheckStatus(message: "Everything matches the printed total.", level: .ok
            )
        }
        
        let amount = Money.text(fromCents: abs(difference))
        if difference > 0 {
            return TotalCheckStatus(message: "Items are less than the printed total by \(amount). A line may be missing or read too low.", level: .warning)
        }
        return TotalCheckStatus(message: "Items are more than the printed total by \(amount). A line may be misread too high or counted twice.", level: .warning)
    }
    
    
}
