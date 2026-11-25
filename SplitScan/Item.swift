//
//  Item.swift
//  SplitScan
//
//  Created by Gopal Kumar on 26/11/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
